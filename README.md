# Entregas | Bootcamp Data & Cloud

Repositorio con mis entregas de las tareas del bootcamp. El entorno (PostgreSQL + pgAdmin con Docker) es el mismo del repo del curso.

## Entorno

Requisito: [Docker Desktop](https://www.docker.com/products/docker-desktop/) instalado y corriendo.

```powershell
Copy-Item .env.sample .env
docker compose up -d
```

| Servicio   | URL / Puerto          | Credenciales (por defecto)             |
| ---------- | --------------------- | -------------------------------------- |
| PostgreSQL | `localhost:5433`      | `myuser` / `mypassword`, DB `postgres` |
| pgAdmin    | http://localhost:8080 | `admin@example.com` / `adminpassword`  |

En pgAdmin, al registrar el servidor usar host `postgres-db` y puerto `5432`.

## Entregas

| Semana | Clase | Tarea                                | Archivo                                                  |
| ------ | ----- | ------------------------------------ | -------------------------------------------------------- |
| 5      | 9     | Crear tablas y consultar ventas      | [`entregas/semana_5/clase_9.sql`](entregas/semana_5/clase_9.sql) |
| 6      | 11    | Diseñar una base transaccional (Biblioteca) | [`entregas/semana_6/clase_11.sql`](entregas/semana_6/clase_11.sql) |

### Cómo correr una entrega

Crear la base `test_db` y ejecutar el archivo contra ella:

```powershell
docker exec -it my_postgres_bootcamp psql -U myuser -d postgres -c "CREATE DATABASE test_db;"
Get-Content entregas\semana_5\clase_9.sql -Raw | docker exec -i my_postgres_bootcamp psql -U myuser -d test_db
```

O abrir el archivo en el Query Tool de pgAdmin, conectado a `test_db`, y ejecutarlo.
