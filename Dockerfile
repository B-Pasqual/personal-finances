FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Copia os arquivos de projeto primeiro para aproveitar cache do restore
COPY PersonalFinances.slnx ./
COPY src/Web/PersonalFinances.Web/PersonalFinances.Web/PersonalFinances.Web.csproj src/Web/PersonalFinances.Web/PersonalFinances.Web/
COPY src/Web/PersonalFinances.Web/PersonalFinances.Web.Client/PersonalFinances.Web.Client.csproj src/Web/PersonalFinances.Web/PersonalFinances.Web.Client/
RUN dotnet restore src/Web/PersonalFinances.Web/PersonalFinances.Web/PersonalFinances.Web.csproj

# Copia o código e publica em Release
COPY src/Web/ src/Web/
RUN dotnet publish src/Web/PersonalFinances.Web/PersonalFinances.Web/PersonalFinances.Web.csproj -c Release -o /app/publish --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app
COPY --from=build /app/publish .

# O Render injeta a variável PORT dinamicamente
ENTRYPOINT ["sh", "-c", "dotnet PersonalFinances.Web.dll --urls http://0.0.0.0:${PORT:-8080}"]