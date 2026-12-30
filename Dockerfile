# Keep this image tag aligned with the Playwright version in requirements.txt.
FROM mcr.microsoft.com/playwright/python:v1.66.0-noble
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 PIP_DISABLE_PIP_VERSION_CHECK=1
WORKDIR /app
COPY requirements.txt .
RUN set -eux; \
    apt-get update; \
    if apt-cache show p7zip-full >/dev/null 2>&1; then \
        archive_package=p7zip-full; \
    elif apt-cache show 7zip >/dev/null 2>&1; then \
        archive_package=7zip; \
    else \
        echo "Neither p7zip-full nor 7zip is available from the configured Debian repositories" >&2; \
        exit 1; \
    fi; \
    apt-get install -y --no-install-recommends "$archive_package" libatomic1; \
    rm -rf /var/lib/apt/lists/*
RUN python -m pip install --no-cache-dir -r requirements.txt
COPY . .
RUN useradd --create-home --uid 10001 botuser && mkdir -p /app/data && chown -R botuser:botuser /app
USER botuser
EXPOSE 10000
CMD ["python", "bot.py"]
