FROM astral/uv:0.14.0@sha256:63f073253f2826c7776cfd6072c08003422c4ada0ed87c7edc734ad2358f2c7f AS uv

FROM python:3.14-alpine@sha256:9d944bbbe74e157fd2489f44c5217fdf29c5edde90a11f1a99626570ae0ce193 AS base
# Alpine carries far fewer system tools than the standard image, so fewer weaknesses (SR-60).
RUN apk upgrade --no-cache
ENV PATH="/srv/.venv/bin:$PATH" PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /srv

# --locked refuses to build if uv.lock doesn't match pyproject.toml. uv also checks
# every package against the fingerprint in uv.lock.
FROM base AS packages
COPY --from=uv /uv /usr/local/bin/uv
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-cache

FROM packages AS test-packages
RUN uv sync --locked --no-cache

FROM base AS test
COPY --from=test-packages /srv/.venv ./.venv
COPY pyproject.toml ./
COPY app ./app
COPY tests ./tests
USER 10001:10001
CMD ["pytest"]

# The image that ships: no uv, no test tools, no tests, and no pip to install more with.
FROM base AS app
RUN rm -rf /usr/local/bin/pip* /usr/local/lib/python3.14/site-packages/pip* /usr/local/lib/python3.14/ensurepip
COPY --from=packages /srv/.venv ./.venv
COPY app ./app
USER 10001:10001
EXPOSE 8000
CMD ["uvicorn", "--factory", "app.main:create_app", "--host", "0.0.0.0", "--port", "8000", "--no-server-header", "--no-access-log"]
