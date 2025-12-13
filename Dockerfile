FROM tomcat:10.1-jdk11-temurin

# Install MySQL client untuk unit test
RUN apt-get update && \
    apt-get install -y default-mysql-client && \
    rm -rf /var/lib/apt/lists/*

# Bersihkan webapps default Tomcat (ROOT, docs, host-manager, manager, examples)
RUN rm -rf /usr/local/tomcat/webapps/*

# Copy seluruh project JSP ke dalam ROOT webapp
COPY . /usr/local/tomcat/webapps/ROOT/

EXPOSE 8080

# Jalankan Tomcat
CMD ["catalina.sh", "run"]

