# Web app container (.NET 10). Build from the WebApp folder:
#   docker build -t eventregistration-web .
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY global.json ./
COPY src/EventRegistration.Web/EventRegistration.Web.csproj src/EventRegistration.Web/
RUN dotnet restore src/EventRegistration.Web/EventRegistration.Web.csproj
COPY src/ src/
RUN dotnet publish src/EventRegistration.Web/EventRegistration.Web.csproj -c Release -o /app --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app .
# The base image listens on 8080 and defines a non-root user.
USER $APP_UID
EXPOSE 8080
ENTRYPOINT ["dotnet", "EventRegistration.Web.dll"]
