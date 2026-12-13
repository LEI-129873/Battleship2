# ── Stage 1: Build ────────────────────────────────────────────────────────────
# Runs on the build machine's own platform ($BUILDPLATFORM): the JAR is the same for every
# architecture, so Maven compiles it once, natively, instead of under emulation for each platform
FROM --platform=$BUILDPLATFORM maven:3.9-eclipse-temurin-21 AS build

# Set the working directory inside the container
WORKDIR /app

# Copy pom.xml first so Maven dependency layer is cached between builds
COPY pom.xml .
RUN mvn dependency:go-offline -q

# Copy source and build the fat JAR (skipping tests for the image build)
COPY src ./src
RUN mvn clean package -DskipTests -q

# ── Stage 2: Run ──────────────────────────────────────────────────────────────
# Built once per target platform (linux/amd64, linux/arm64); only copies the JAR, so no emulation is needed
FROM eclipse-temurin:21-jre-alpine

WORKDIR /app

# Copy only the executable JAR from the build stage
COPY --from=build /app/target/BattleshipGamePlayer-2.0.jar app.jar

# Expose the REST server port (the port your server listens on)
EXPOSE 8080

# Runs the app, enabling assertions for better debugging
ENTRYPOINT ["java", "-ea", "-jar", "app.jar"]