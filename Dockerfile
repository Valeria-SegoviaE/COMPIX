FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

COPY Compix.Api/Compix.Api.csproj Compix.Api/
RUN dotnet restore Compix.Api/Compix.Api.csproj

COPY Compix.Api/ Compix.Api/
WORKDIR /src/Compix.Api
RUN dotnet publish Compix.Api.csproj -c Release -o /app/publish --no-restore /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app
COPY --from=build /app/publish .
EXPOSE 10000
ENTRYPOINT ["sh", "-c", "exec dotnet Compix.Api.dll --urls http://0.0.0.0:${PORT:-10000}"]
