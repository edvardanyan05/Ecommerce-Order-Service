# ---- Build stage: compile the jar with Maven ----
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app

# Download dependencies first so this layer is cached between builds
COPY pom.xml .
RUN mvn -B dependency:go-offline

COPY src ./src
# Tests run in the CI "Build and Test" step (against a real Postgres), so skip them here
RUN mvn -B clean package -DskipTests

# ---- Runtime stage: small JRE image with only the jar ----
FROM eclipse-temurin:21-jre
WORKDIR /app

COPY --from=build /app/target/*.jar app.jar

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
