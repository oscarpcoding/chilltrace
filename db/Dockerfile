FROM postgres:18-alpine@sha256:8b91ad9fee480dd9c050dd82285299bd6922db2a7cf19afb00fdb936ec561ce5
# Take Alpine's security fixes, and remove gosu: it only matters when starting as root,
# which we never do, and it carried 30 known High or Critical weaknesses (SR-60).
RUN apk upgrade --no-cache && rm /usr/local/bin/gosu
COPY pg_hba.conf /etc/chilltrace/pg_hba.conf
COPY start.sh migrate.sh /usr/local/bin/
COPY migrations /etc/chilltrace/migrations
USER postgres
ENTRYPOINT ["start.sh"]
CMD []
