FROM node:22-bookworm-slim
WORKDIR /app
COPY package.json ./
RUN npm install --omit=dev --ignore-scripts --no-fund
COPY core.mjs worker.mjs ./
USER node
EXPOSE 3000
CMD ["node","core.mjs"]
