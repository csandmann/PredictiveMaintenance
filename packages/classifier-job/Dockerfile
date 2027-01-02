# Build from the repository root:
# docker build --file packages/classifier-job/Dockerfile --tag classifier .

# Stage 1: install the job, the classifier and its dependencies exactly as in uv.lock
FROM python:3.13-slim AS build
RUN pip install --no-cache-dir uv==0.14.0
WORKDIR /build
COPY pyproject.toml uv.lock ./
COPY packages packages
ENV UV_PROJECT_ENVIRONMENT=/app UV_COMPILE_BYTECODE=1
RUN uv sync --locked --no-dev --no-editable --package classifier-job

# Stage 2: the image that runs in Azure, without uv and source files
FROM python:3.13-slim
COPY --from=build /app /app
RUN useradd --no-create-home classifier
USER classifier
ENTRYPOINT ["/app/bin/classifier-job"]
