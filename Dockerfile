FROM python:3.13

ENV PYTHONUNBUFFERED 1

WORKDIR /app

COPY requirements.txt .

RUN pip install -r requirements.txt

COPY ./code /app/

EXPOSE 8000
CMD ["gunicorn", "cinema_tickets.wsgi:application", "--bind", "0.0.0.0:8000"]