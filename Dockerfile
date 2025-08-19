FROM --platform=linux/amd64 node:20-slim

ARG UID=10001
RUN adduser \
    --disabled-password \
    --gecos "" \
    --home "/home/appuser" \
    --shell "/sbin/nologin" \
    --uid "${UID}" \
    appuser

WORKDIR /app

ENV LIVEKIT_URL=wss://drfullstackrandom-url.livekit.cloud
ENV LIVEKIT_API_KEY=drfullstackrandomAPIKey123
ENV LIVEKIT_API_SECRET=drfullstackrandomAPISecret456
ENV OPENAI_API_KEY=sk-proj-1234567890-drfullstack


RUN apt-get update && apt-get install -y ca-certificates openssl wget python3 make g++ && \
    update-ca-certificates && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

COPY package*.json ./
COPY tsconfig.json ./

RUN npm install --legacy-peer-deps

COPY . .

RUN npm run build

RUN npm prune --omit=dev --legacy-peer-deps
COPY .env .env

USER appuser

EXPOSE 3000

CMD ["node", "dist/agent.js", "start"]

