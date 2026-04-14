# ========================
# Builder Stage
# ========================
FROM ruby:4.0.2-slim AS builder

ENV LANG=C.UTF-8 \
    TZ=Asia/Tokyo \
    BUNDLE_PATH=/bundle \
    BUNDLE_APP_CONFIG=/bundle \
    BUNDLE_JOBS=4

RUN apt-get update -qq && apt-get install -y --no-install-recommends \
    build-essential \
    default-libmysqlclient-dev \
    git \
    pkg-config \
    libssl-dev \
    libreadline-dev \
    zlib1g-dev \
    libyaml-dev \
    curl \
    vim \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile Gemfile.lock ./

RUN bundle config set path '/bundle' \
    && bundle install --jobs=4 --retry=3

COPY . .

# ========================
# Runtime Stage
# ========================
FROM ruby:4.0.2-slim

ENV LANG=C.UTF-8 \
    TZ=Asia/Tokyo \
    BUNDLE_PATH=/bundle \
    BUNDLE_APP_CONFIG=/bundle \
    PATH=/bundle/ruby/3.3.0/bin:$PATH

RUN apt-get update -qq && apt-get install -y --no-install-recommends \
    default-mysql-client \
    default-libmysqlclient-dev \
    curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# builder から必要なものだけをコピー
COPY --from=builder /bundle /bundle
COPY --from=builder /app /app

# Entrypoint のコピーと権限付与
COPY entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/entrypoint.sh
ENTRYPOINT ["entrypoint.sh"]

EXPOSE 3100

# 起動コマンド
CMD ["bundle", "exec", "rails", "s", "-b", "0.0.0.0", "-p", "3100"]