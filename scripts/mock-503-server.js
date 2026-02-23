import { createServer } from "node:http";

const PORT = 8443;

const server = createServer((req, res) => {
  console.log(`[Mock Server] Received ${req.method} request to ${req.url}`);

  let body = "";
  req.on("data", (chunk) => {
    body += chunk.toString();
  });

  req.on("end", () => {
    if (body) {
      console.log("[Mock Server] Request Body:", body);
    }

    // Always return a 503 Overloaded Error
    res.writeHead(503, {
      "Content-Type": "application/json",
      "Access-Control-Allow-Origin": "*",
    });

    const errorResponse = {
      error: {
        message: "The server is currently overloaded. Please try again later.",
        type: "server_error",
        code: "overloaded",
      },
    };

    console.log(`[Mock Server] Responding with 503 Service Unavailable.\n`);
    res.end(JSON.stringify(errorResponse));
  });
});

server.listen(PORT, () => {
  console.log(`Mock 503 Server listening on http://localhost:${PORT}`);
  console.log(`Press Ctrl+C to stop.`);
});
