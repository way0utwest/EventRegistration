# Data API builder with this project's config baked in.
# Pin the version: config options change between releases. Test before upgrading,
# and keep the $schema version in dab-config.json the same as this tag.
FROM mcr.microsoft.com/azure-databases/data-api-builder:2.0.12

COPY dab-config.json /App/dab-config.json

# The base image runs as root. Use the non-root user it already defines.
USER $APP_UID

# DAB listens on 5000 (ASPNETCORE_URLS in the base image).
# The connection string comes from DAB_CONNSTRING at run time, never from this image.
EXPOSE 5000
