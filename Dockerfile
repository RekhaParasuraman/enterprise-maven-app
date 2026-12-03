# Build stage
FROM maven:3.9.9-eclipse-temurin-17 AS build

WORKDIR /app

COPY . .

RUN mvn -pl payment-service -am clean package

# Runtime stage
FROM eclipse-temurin:17-jre

WORKDIR /app

COPY --from=build /app/common-library/target/common-library-1.0-SNAPSHOT.jar common-library.jar
COPY --from=build /app/payment-service/target/payment-service-1.0-SNAPSHOT.jar payment-service.jar

CMD ["java", "-cp", "payment-service.jar:common-library.jar", "com.example.payment.PaymentApp"]
