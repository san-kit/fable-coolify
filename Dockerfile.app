# ==============================================================================
# Fable Frontend - Multi-stage Docker Build
# ==============================================================================

FROM node:18.16.1 AS builder

WORKDIR /app

ARG REACT_APP_API_ENDPOINT
ARG REACT_APP_LOG_ENDPOINT
ARG REACT_APP_JOB_ENDPOINT
ARG REACT_APP_CLIENT_ENDPOINT
ARG REACT_APP_DATA_CDN
ARG REACT_APP_DATA_CDN_QUALIFIER
ARG REACT_APP_ENVIRONMENT
ARG REACT_APP_AUTH0_DOMAIN
ARG REACT_APP_AUTH0_CLIENT_ID
ARG REACT_APP_AUTH0_AUD
ARG REACT_APP_CHARGEBEE_SITE
ARG REACT_APP_AMPLITUDE_KEY
ARG REACT_APP_POSTHOG_KEY
ARG REACT_APP_EXTENSION_ID

ENV REACT_APP_API_ENDPOINT=$REACT_APP_API_ENDPOINT
ENV REACT_APP_LOG_ENDPOINT=$REACT_APP_LOG_ENDPOINT
ENV REACT_APP_JOB_ENDPOINT=$REACT_APP_JOB_ENDPOINT
ENV REACT_APP_CLIENT_ENDPOINT=$REACT_APP_CLIENT_ENDPOINT
ENV REACT_APP_DATA_CDN=$REACT_APP_DATA_CDN
ENV REACT_APP_DATA_CDN_QUALIFIER=$REACT_APP_DATA_CDN_QUALIFIER
ENV REACT_APP_ENVIRONMENT=$REACT_APP_ENVIRONMENT
ENV REACT_APP_AUTH0_DOMAIN=$REACT_APP_AUTH0_DOMAIN
ENV REACT_APP_AUTH0_CLIENT_ID=$REACT_APP_AUTH0_CLIENT_ID
ENV REACT_APP_AUTH0_AUD=$REACT_APP_AUTH0_AUD
ENV REACT_APP_CHARGEBEE_SITE=$REACT_APP_CHARGEBEE_SITE
ENV REACT_APP_AMPLITUDE_KEY=$REACT_APP_AMPLITUDE_KEY
ENV REACT_APP_POSTHOG_KEY=$REACT_APP_POSTHOG_KEY
ENV REACT_APP_EXTENSION_ID=$REACT_APP_EXTENSION_ID
ENV DISABLE_ESLINT_PLUGIN=true
ENV GENERATE_SOURCEMAP=false

COPY workspace/package.json workspace/package.json
COPY workspace/yarn.lock workspace/yarn.lock

RUN node -e "const p=require('./workspace/package.json'); p.private=true; require('fs').writeFileSync('./workspace/package.json', JSON.stringify(p, null, 2));"

COPY workspace/packages/ workspace/packages/

WORKDIR /app/workspace
RUN yarn install --frozen-lockfile || yarn install

WORKDIR /app/workspace/packages/common
RUN npx tsc -b

WORKDIR /app/workspace/packages/client
RUN CI=false npx react-scripts build

# ==============================================================================
# Stage 2: Serve with nginx
# ==============================================================================
FROM nginx:1.25-alpine

COPY --from=builder /app/workspace/packages/client/build /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
