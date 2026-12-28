FROM python:3.14-alpine@sha256:9d944bbbe74e157fd2489f44c5217fdf29c5edde90a11f1a99626570ae0ce193
# Take Alpine's security fixes, and remove pip: nothing gets installed here.
RUN apk upgrade --no-cache \
    && rm -rf /usr/local/bin/pip* /usr/local/lib/python3.14/site-packages/pip* /usr/local/lib/python3.14/ensurepip
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
COPY forward.py /srv/forward.py
USER 10001:10001
EXPOSE 8000
CMD ["python", "/srv/forward.py"]
