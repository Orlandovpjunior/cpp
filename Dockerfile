# ========== ETAPA 1: compilar ==========
FROM ubuntu:22.04 AS build

# Compilador, CMake e as bibliotecas de que o Drogon precisa (versões -dev)
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential cmake git ca-certificates \
        libjsoncpp-dev uuid-dev zlib1g-dev libssl-dev \
    && rm -rf /var/lib/apt/lists/*

# Compila e instala o Drogon em /usr/local (mesma versão usada no CI)
RUN git clone --depth 1 --branch v1.9.12 --recurse-submodules \
        https://github.com/drogonframework/drogon /drogon \
    && cmake -S /drogon -B /drogon/build -DCMAKE_BUILD_TYPE=Release -DBUILD_EXAMPLES=OFF \
    && cmake --build /drogon/build -j"$(nproc)" \
    && cmake --install /drogon/build \
    && rm -rf /drogon

# O código vem depois do Drogon: mudar o código não recompila o Drogon
WORKDIR /src
COPY . .
RUN cmake -B build -DCMAKE_BUILD_TYPE=Release \
    && cmake --build build --target estudos -j"$(nproc)"

# ========== ETAPA 2: rodar ==========
FROM ubuntu:22.04

# Só as bibliotecas necessárias em execução (sem -dev, sem compilador)
RUN apt-get update && apt-get install -y --no-install-recommends \
        libjsoncpp25 libuuid1 zlib1g libssl3 ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Usuário sem privilégios; /app é dele porque o Drogon cria a pasta uploads/
RUN useradd --system appuser && install -d -o appuser /app
WORKDIR /app

# Traz da etapa 1 apenas o executável
COPY --from=build /src/build/estudos .

USER appuser
EXPOSE 5555
CMD ["./estudos"]
