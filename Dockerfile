FROM node:20
WORKDIR /app

COPY package.json ./
RUN npm install

COPY hardhat.config.js ./
COPY contracts ./contracts
COPY test ./test

RUN npx hardhat compile

CMD ["npx", "hardhat", "test"]
