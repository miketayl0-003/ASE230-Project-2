Library REST API (Laravel, Docker and Hugo)

A containerized Laravel REST API for managing Books and Loans, backed by PHP 8.4, Nginx, MySQL, and Laravel Sanctum token authentication.

----------------------------------------------------------------

Prerequisites:

Ensure you have the following installed and configured:
- Docker Engine and the Docker Compose plugin (docker compose)
- bash and curl (plus zip and unzip for packaging)
- Port 8000 available on localhost

----------------------------------------------------------------

Start the Application:

From the project root directory, run:
bash setup.sh

What setup.sh Does:
1. Generates the Laravel environment file from env.example
2. Kills any other Docker containers running on port 8000
3. Starts the MySQL, PHP, and Nginx containers
4. Waits for MySQL to pass its healthcheck
5. Installs dependencies, runs database migrations and seeders
6. Exposes the API at http://localhost:8000

Re-run Setup Without Losing Data:
bash setup.sh

----------------------------------------------------------------

Demo Account:

Use the seeded demo user to request a Sanctum bearer token via POST /api/login:

Field    Value
Email    demo@example.com
Password password123

----------------------------------------------------------------

API Endpoints Overview:

Authentication
Method Endpoint       Description                Protection
POST   /api/login    Authenticate and get token Public
POST   /api/logout   Invalidate token           auth:sanctum

Books (Public)
Method Endpoint               Description
GET    /api/books             List all books
GET    /api/books/{id}        Get book by ID
GET    /api/books/search      Search books (?q=...)
POST   /api/books             Create new book
PUT    /api/books/{id}        Update book
DELETE /api/books/{id}        Delete book

Loans (Protected via auth:sanctum)
Method Endpoint                     Description
POST   /api/loans                   Create new loan
PUT    /api/loans/{id}/return       Mark loan as returned
GET    /api/loans/user/{id}         Get loans for specific user
DELETE /api/loans/{id}              Delete loan

----------------------------------------------------------------

Running the Tests:

Automated cURL Test Suite
From project root, run:
bash code/test_curl.sh

Tests include:

- Sanctum login/logout and token revocation
- Public Books CRUD and search endpoints
- Validation errors (HTTP 422) and missing-resource errors (HTTP 404)
- Protected Loans endpoints

Browser Test Client:

1. Open via Nginx (not file://):
   http://localhost:8000/test_client.html
2. Use Token Mode selector:
   - Valid Token
   - Missing Token
   - Invalid Token
3. Click "Run All Token & Endpoint Checks"

----------------------------------------------------------------

Stop and Reset:

Stop Application (Preserve Data)
docker compose down

Complete Reset:

docker compose down -v
rm -rf code/laravel
bash setup.sh

----------------------------------------------------------------

Sources:

I used the sample code from the ASE-230 GitHub, specificlly the Module 3 Hugo templates,
as well as using the Project 2 Example to structure my project, with some of the code.

I also used an LLM (Ecosia AI) to debug the code I have written. I did not have it
generate code from scratch.
