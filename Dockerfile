FROM python:3.12-alpine

RUN apk add --no-cache --virtual .tmp-packeges build-base \
    && pip install dumb-init==1.2.5\
    && apk del .tmp-packeges

RUN apk add --no-cache git

# Upgrade zlib to fix CVE-2026-4738
RUN apk upgrade --no-cache zlib
# Upgrade OpenSSL to fix CVE-2026-107493 and CVE-2026-124709
RUN apk add --no-cache openssl=3.5.10-r0
# Upgrade busybox to fix CVE-2026-140044
RUN apk upgrade --no-cache busybox

RUN mkdir /app
COPY requirements.txt /app/
RUN pip install -r /app/requirements.txt

# Upgrade krb5 to the fixed version
RUN apk upgrade --no-cache krb5

RUN addgroup -S app && adduser -S -G app app
RUN chown -R app:app /app
USER app

COPY . /app/

WORKDIR /app

RUN git config --global --add safe.directory /app

VOLUME ["/app/reports"]
ENTRYPOINT ["/usr/local/bin/dumb-init", "--"]
CMD ["python3", "/app/main.py"]