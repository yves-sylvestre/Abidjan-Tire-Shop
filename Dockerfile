
FROM tomcat:10.1.63-jre17-temurin-noble

# Remove Tomcat's default ROOT application
RUN rm -rf /usr/local/tomcat/webapps/ROOT

# Deploy the Tire Shop application as the ROOT application
COPY target/tire-shop-1.0.0.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
