# Dockerfile de desenvolvimento (este app é só ambiente de estudo, não vai a produção).
FROM ruby:3.4.8

# Dependências de sistema: build, libpq (pg) e nodejs
RUN apt-get update -qq && apt-get install -y build-essential libpq-dev nodejs

WORKDIR /app

# Instala as gems primeiro (cache de layer)
COPY Gemfile Gemfile.lock ./
RUN bundle install

# Copia o restante do código
COPY . .

EXPOSE 3000

CMD ["bin/rails", "server", "-b", "0.0.0.0"]
