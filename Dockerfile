# Use an official Python runtime as a parent image.
# Python 3.8 is chosen because Django 2.2.5 (the version in requirements.txt) supports Python 3.5–3.9.
FROM python:3.9-slim

# Set environment variables to prevent Python from writing .pyc files and to ensure output is sent straight to the terminal.
ENV PYTHONDONTWRITEBYTECODE 1
ENV PYTHONUNBUFFERED 1

# Set the working directory inside the container.
WORKDIR /app

# Install any needed system packages.
# (This project uses SQLite by default, so no database client libraries are required.
# If you switch to PostgreSQL later, you would add libpq-dev here.)
# RUN apt-get update && apt-get install -y --no-install-recommends \
#     gcc \
#     && rm -rf /var/lib/apt/lists/*

# Copy only the requirements file first to leverage Docker cache.
COPY requirements.txt /app/

# Install Python dependencies.
RUN pip install --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Copy the rest of the project code into the container.
COPY . /app/

# Run Django's database migrations.
RUN python manage.py migrate

# Expose the port that Django's development server uses.
EXPOSE 8000

# Start the Django development server, binding to 0.0.0.0 so it is reachable from outside the container.
# The README recommends `python manage.py runserver` for local development.
CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]