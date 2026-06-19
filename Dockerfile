# Use official Node.js 18 Alpine image (lightweight)
FROM node:18-alpine

LABEL maintainer="vtu27331@veltech.edu.in"
LABEL version="1.0.0"
LABEL description="o2h DevOps Assessment Node.js App"

# Set working directory inside the container
WORKDIR /app

# Copy package.json first for better layer caching
COPY package*.json ./

# Install only production dependencies
RUN npm install --omit=dev

# Copy the rest of the application code
COPY . .

# Document the port the app listens on
EXPOSE 3000

# Start the application (exec form for proper signal handling)
CMD ["node", "app.js"]
