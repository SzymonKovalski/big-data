/etc/kafka/docker/run &

# Wait for Kafka to start
sleep 10

/opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --create --topic test-topic
/opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --create --topic locations-topic

tail -f /dev/null