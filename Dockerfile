# ---------- Stage 1: construcción con Gradle (JDK 21) ----------
FROM gradle:8.5-jdk21 AS build
WORKDIR /app
COPY . .
# Se usa el wrapper del proyecto (Gradle 9.8.2) para respetar la versión con que se desarrolló la API
RUN sed -i 's/\r$//' gradlew && chmod +x gradlew
RUN ./gradlew bootJar --no-daemon

# ---------- Stage 2: ejecución con OpenJDK 21 ----------
FROM openjdk:21-jdk-slim
WORKDIR /app
# Nombre del archivo: rootProject.name (settings.gradle) + "-" + version (build.gradle)
COPY --from=build /app/build/libs/discografia-1.jar app.jar
EXPOSE 3000
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "app.jar"]
