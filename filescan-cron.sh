#!/bin/bash
# Installed as a before-starting hook in the NextCloud container.
# Starts crond with a files:scan job so externally added files get indexed.

INTERVAL="${FILESCAN_INTERVAL_MIN:-15}"

# Install the cron entry for www-data
echo "*/${INTERVAL} * * * * php /var/www/html/occ files:scan --all" \
  | crontab -u www-data -

# Start cron in the background
cron

echo "File scan cron started: every ${INTERVAL} minutes"
