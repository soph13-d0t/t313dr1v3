import "@typespec/http";
import "@typespec/openapi";
import "@typespec/openapi3";

import "./common.tsp";
import "./system.tsp";
import "./auth.tsp";
import "./channels.tsp";
import "./events.tsp";
import "./files.tsp";
import "./uploads.tsp";
import "./shares.tsp";
import "./jobs.tsp";
import "./storage.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;

/**
 * Backend-first API for rclone and other t313dr1v3 clients. Upload sessions are
 * durable, API instances are stateless, and completed files are immediately readable.
 */
@service(#{ title: "t313dr1v3 API" })
@info(#{ version: "1.0.0", summary: "Telegram-backed cloud drive API" })
@server("/api", "Current t313dr1v3 server")
namespace t313dr1v3;
