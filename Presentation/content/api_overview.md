# Project 2: Library via Laravel, Docker, and Hugo
## API Overview

*Michael Taylor*


---

## What does this API do?

This is a simple REST API for managing a library (books and loans) 
using both PHP and MySQL.

There are 10 total endpoints:
6 for managing the books themselves, and 4 for the loans, with all 4 of the loan endpoints requiring Bearer Tokens 

---

## Book Endpoints

| # | Method | Endpoint | Auth |
|---|---|---|---|
| 1 | GET | /books | none |
| 2 | GET | /books/{id} | none |
| 3 | GET | /books/search | none |
| 4 | POST | /books | none |
| 5 | PUT | /books/{id} | none |
| 6 | DELETE | /books/{id} | none |

---

## Loan Endpoints

| # | Method | Endpoint | Auth |
|---|---|---|---|
| 7 | POST | /loans | Bearer Token |
| 8 | PUT | /loans/{id}/return | Bearer Token |
| 9 | GET |/loans/user/{user_id} | Bearer Token |
| 10 | DELETE | /loans/{id} | Bearer Token |

---

## Database

Table: `books` — id, title, author, created_at
Table: `loans` — id, book_id, user_id, loan_date, return_date, status

For further information, please see: `code/schema.sql`.

---

## GET /books

Note: This is assuming that there is already a book in the database

Command:
```bash
curl http://localhost:8080/books
```

Result:
```json
"{success":true,"data":{"1":{"id":1,"title":"Green Eggs and Ham","author":"Dr. Seuss"}}}
```

---

## GET /books/{id}

Command:
```bash
curl http://localhost:8080/books/1
```

Result:
```json
{"success":true,"data":{"id":1,"title":"Green Eggs and Ham","author":"Dr. Seuss"}}
```

If a book with that ID is not in the database, a 404 error is returned.

---

## POST /books

Command:
```bash
curl -X POST http://localhost:8080/books \
  -H "Content-Type: application/json" \
  -d '{"title":"The Cat in the Hat","author":"Dr. Seuss"}'
```

Result:
```json
{"success":true,"data":{"id":2,"title":"The Cat in the Hat","author":"Dr. Seuss"}}
```

---

## GET /books/search

Command:
```bash
curl -X GET "http://localhost:8080/books/search?author=Seuss"
```

Result:
```json
{"success":true,"data":[{"id":1,"title":"Green Eggs and Ham","author":"Dr. Seuss"},
{"id":2,"title":"The Cat in the Hat","author":"Dr. Seuss"}]}
```

---

## PUT /books/{id}

Command:

```bash
curl -X PUT "http://localhost:8080/books/1" \
  -H "Content-Type: application/json" \
  -d '{"title":"Horton Hears a Who!","author":"Dr. Seuss"}'
```

Result:
```json
{"success":true,"data":{"id":1,"title":"Horton Hears a Who!","author":"Dr. Seuss"}}
```

---

## DELETE /books/{id}

Command:

```bash
curl -X DELETE "http://localhost:8080/books/1"
```
Result:
```json
{"success":true,"message":"Book deleted. Bye bye!"}
```

---

## POST /loans (Token Required)
Command:
```bash
curl -X POST "http://localhost:8080/loans" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer library_password" \
  -d '{"book_id":1,"user_id":1}'
```
Result:
```json
{"success":true,"data":{"id":2,"book_id":1,"user_id":1,
"loan_date":"2026-10-23","return_date":null}}
```
---

## PUT /loans/{id}/return (Token Required)
Command:
```bash
curl -X PUT "http://localhost:8080/loans/1/return" \
  -H "Authorization: Bearer library_password"
```
Result:
```json
{"success":true,"data":{"id":1,"book_id":1,"user_id":1,
"loan_date":"2026-10-23","return_date":"2026-10-23"}}
```

---
## GET /loans/user/{user_id} *(Token Required)*
**Note:** This is assuming that there is a loan in the database

Command:
```bash
curl -X GET "http://localhost:8080/loans/user/1" \
  -H "Authorization: Bearer library_password"
```
Result:
```json
{"success":true,"data":[{"id":3,"book_id":1,"user_id":1,"loan_date":"2026-10-23","return_date":null}]}
```

---

## DELETE /loans/{id} *(Token Required)*

Command:
```bash
curl -X DELETE "http://localhost:8080/loans/1" \
  -H "Authorization: Bearer library_password"
```
Result:
```json
{"success":true,"message":"Loan deleted. Au revoir!"}
```

---

## How Does Authentication Work?

`auth.php` checks the `Authorization` header for the Bearer token, `library_password`.

If there is no match, a 401 error will be thrown.

---

## Testing the API

`code/test_curl.sh` — Shell script for testing and manipulating the API endpoints

`code/index.html` — Website that allows you to interact with the database via a web browser
