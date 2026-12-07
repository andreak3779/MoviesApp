# Deploy to Azure Container Apps

Runs the Web API and the MVC app. The API is reachable only from inside the environment, and the web
app only from the IP address you give. Meant for a short-lived demonstration, such as a cloud sandbox.

The Angular client is not included: its API address is fixed to `localhost` at build time.

## Before the session

1. In GitHub, run **Actions → Release Images** on `main` with target `all`.
2. Make the `moviesapp-web-api` and `moviesapp-mvc-web` packages public (package settings).
3. Look up your public IPv4 address.
4. `git pull`, so your copy matches the commit the images were built from.

## In the session

1. `az login` with the sandbox account.
2. `az group list --output table` shows the resource group to use.
3. `./infra/azure/deploy.sh <resource-group> <your-public-ip>`
4. Open the web app, register, and add a movie.
5. Take screenshots, and save the output of
   `az containerapp logs show -n web-api -g <resource-group> --tail 50`.
6. `az logout`.

Check screenshots and logs for account or subscription IDs before sharing them.

## Limits

- Data is lost when a container restarts, because SQLite is stored inside it.
- Logs are streamed, not kept.
- Not a production setup.
