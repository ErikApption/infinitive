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
ENTRYPOINT ["infinitive"]
