pip install --no-cache-dir \
    nltk \
    wordcloud \
    vaderSentiment \
    scikit-learn \
    pandas \
    warsaw-data-api

/opt/spark/sbin/start-worker.sh spark://spark-master:7077 

# There is no python by default in the image, so we need to create a symbolic link to python3
if [ ! -e /usr/bin/python ]; then
    ln -s /usr/bin/python3 /usr/bin/python
fi

tail -f /opt/spark/logs/spark-*.out