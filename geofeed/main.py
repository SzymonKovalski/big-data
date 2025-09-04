import os
import warsaw_data_api
import time
from kafka import KafkaProducer
import json
import socket

state = os.getenv("STATE")

if state == "stop":
    print("Stopping the script. To collect data, set STATE to 'collect'.")
    exit(0)

ztm = warsaw_data_api.ztm(apikey=os.getenv("UMW_API_KEY"))
broker = os.getenv("KAFKA_BROKER")

print("Connecting to Kafka broker at", broker, flush=True)

producer = None
start_time = time.time()
retry_timeout = 300  # 5 minutes in seconds

while True:
    try:
        # Try to connect to Kafka broker to check if it's up
        host, port = broker.split(":")
        with socket.create_connection((host, int(port)), timeout=5):
            pass

        producer = KafkaProducer(
            bootstrap_servers=broker,
            value_serializer=lambda v: json.dumps(v).encode("utf-8"),
        )
        print("Connected to Kafka broker", flush=True)
        print("Starting data collection(1)...", flush=True)

        break
    except Exception as e:
        if time.time() - start_time > retry_timeout:
            raise RuntimeError("Kafka broker not available after 5 minutes.") from e
        print(f"Kafka not available yet: {e}. Retrying...", flush=True)
        time.sleep(5)

##O TUTAJ O-----------------------------------------------------------------------------------
print("Starting data collection...", flush=True)
while True:
    try:
        locations = ztm.get_buses_location()
        
        # Lista do przechowywania przetworzonych danych do logowania
        processed_locations_for_log = [] 
        
        for location_data in locations:
            # Tworzenie słownika, który będzie wysłany do Kafki
            message_value = {
                "line": location_data.lines,
                "brigade": location_data.brigade,
                "type": "bus" if location_data.type == 1 else "tram",
                "lat": location_data.location.latitude,
                "lon": location_data.location.longitude,
                "timestamp": location_data.time.isoformat(),
            }
            
            producer.send(
                "locations-topic",
                value=message_value,
            )
            # Dodaj przetworzony słownik do listy do logowania
            processed_locations_for_log.append(message_value) 

        
        producer.flush()
        time.sleep(10)
        
    except Exception as e:
        print(f"An error occurred: {e}", flush=True) # Dodano flush=True dla pewności
        print("Retrying...", flush=True)
        time.sleep(5)