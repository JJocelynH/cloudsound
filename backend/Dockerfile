FROM python:3.9-slim

ENV DB_NAME="your-rds-db-name" \
    DB_USER="your-rds-user" \
    DB_PASSWORD="your-rds-password" \
    DB_HOST="your-rds-endpoint.amazonaws.com" \
    DB_PORT="5432"

WORKDIR /app

COPY src/requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt -t ./package

COPY src/ ./package/

RUN cd package && zip -r ../lambda_function.zip .

CMD ["echo", ".zip backend created"]