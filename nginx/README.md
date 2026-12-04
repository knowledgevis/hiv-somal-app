# HTTP proxy

Build the Girder 3.2.18 image from the checked-out source with
`docker compose build girder`. The Girder web client must be rebuilt whenever
`nginx/girder.cfg` changes.

Before switching an existing Girder 5 installation to Girder 3, back up its
database and assetstore. Database compatibility across this downgrade has not
been established; use a separate database until it has been verified.

Start the services with `docker compose up -d`. Nginx serves HTTP only. The
frontend/load-balancer target is `http://<host>:8080/`; it serves the frontend
and returns 404 for `/girder/`. Girder's separate web interface is
`http://<host>:8081/girder/`. Restrict port 8081 to approved client IPs in the
AWS security group. The frontend continues to access Girder's API over the
private Compose network at `http://girder:8080/api/v1`.

If the load balancer terminates TLS, configure its target protocol as HTTP and
forward `X-Forwarded-Proto`. Nginx passes that value to the frontend and Girder;
the frontend marks its session cookie Secure only when this trusted header says
the original browser request used HTTPS. Direct HTTP access uses a non-Secure
cookie.

Restrict inbound port 8080 to the load balancer's security group in AWS. Do not
allow general client access to this HTTP target port if the load balancer is
responsible for public TLS. Restrict port 8081 to the IPs allowed to access
Girder directly. MongoDB remains bound to host loopback only.

Girder and the frontend use separate browser sessions, so sign in separately to
each interface. If the browser previously accessed Girder directly on this
host, remove the old `girderToken` cookie with path `/`; it can otherwise be
sent to the frontend until it expires.
