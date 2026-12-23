FROM python:3.12-alpine
COPY monitor.py /opt/monitor.py
USER 65534:65534
CMD ["python3", "-u", "/opt/monitor.py"]
