#!/bin/sh

set -e

echo Waiting for database...

while ! pg_isready -h ${PGHOST} -p ${PGPORT}; do sleep 0.25; done; 

echo Database is now available

bundle exec rails db:chatwoot_prepare

bundle exec rails db:migrate

# `-b ::` e non `0.0.0.0`: la rete privata di Railway è IPv6, e con 0.0.0.0 Chatwoot non era
# raggiungibile da n8n su chatwoot.railway.internal. Puma lo traduce in tcp://[::]:PORT, che su
# Linux accetta anche IPv4, quindi il dominio pubblico continua a funzionare.
multirun \
    "bundle exec sidekiq -C config/sidekiq.yml" \
    "bundle exec rails s -b :: -p $PORT"

false
