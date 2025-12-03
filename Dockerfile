FROM tomcat:9.0-jdk11-temurin

# Bersihkan webapps default Tomcat (ROOT, docs, host-manager, manager, examples)
RUN rm -rf /usr/local/tomcat/webapps/*

# Copy seluruh project JSP ke dalam ROOT webapp
COPY . /usr/local/tomcat/webapps/ROOT/

EXPOSE 8080

# Jalankan Tomcat
CMD ["catalina.sh", "run"]


