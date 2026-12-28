FROM python:3.12-slim
RUN pip install oracledb==2.5.1
COPY app.py /app.py
CMD ["python","/app.py"]
