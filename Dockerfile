FROM golang:1.21-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -o /infinitive .

FROM alpine:3.19
COPY --from=build /infinitive /usr/local/bin/infinitive
WORKDIR /data
EXPOSE 8080

ENV SERIAL_DEVICE=/dev/ttyUSB0
ENV HTTP_PORT=8080
ENV MQTT_URL=""
ENV INSTANCE_NAME="infinitive"
ENV DEBUG="false"

ENTRYPOINT ["/bin/sh", "-c", "\
  /usr/local/bin/infinitive \
    -httpport=${HTTP_PORT} \
    -serial=${SERIAL_DEVICE} \
    -instance=${INSTANCE_NAME} \
    $( [ -n \"$MQTT_URL\" ] && echo \"-mqtt=${MQTT_URL}\" ) \
    $( [ \"$DEBUG\" = \"true\" ] && echo \"-debug\" ) \
"]
