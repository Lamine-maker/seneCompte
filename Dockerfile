FROM eclipse-temurin:21-jre
WORKDIR /app
COPY target/seneCompte.jar seneCompte.jar
ENTRYPOINT ["java", "-jar", "seneCompte.jar"]
