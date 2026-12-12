---
marp: true
size: 4:3
---

# Project 2 Plan

**Submission Deadline:** December 11

**Find the exact dates yourself** in `Canvas/Information/ASE 230 Schedule`
(HW4, HW5, Midterm 2, Project 2). The dates are not given in this file or in HW4.
Canvas is the official source for exact deadlines.

---

## Course Deadlines (from Canvas)

| Item | Due date |
|---|---|
| HW4 | Oct 16 |
| HW5 | Nov 27 |
| Midterm 2 | Dec 2 |
| Project 2 | Dec 11 |

---

## Your Project 2 Submission Date

1. **When (Plan): Dec 4; one week before deadline**  
2. **When (Actual): Dec 11**
3. **Comment: I had a *lot* of troubleshooting to do, plus I got very busy with other classes**

---

## Planned API Endpoints

Project 2 re-implements your **Project 1 API** in Laravel. List the **10 resource
endpoints** you will implement. Mark Bearer-token-protected endpoints with `*`
(at least 2 required). `POST /api/login` and `POST /api/logout` are extra and do
not count toward the 10. Leave "Implemented On" blank for now — in Project 2 you
will fill in the actual date you finished each endpoint.

Example format (replace `<resources>` with **your own** resource name):

```txt
* means Bearer token required
GET /api/<resources> → Get all <resources>
GET /api/<resources>/1 → Get one <resource> by ID
POST /api/<resources> → Create a new <resource> *
PUT /api/<resources>/1 → Update a <resource> *
DELETE /api/<resources>/1 → Delete a <resource> *
```

**Do not use `students` / `courses`** (the example domain) — use your own Project 1 domain.
If you use it, **Assignment 4 is graded as 0%**.

| # | Project 1 endpoint | Laravel endpoint (`/api/...`) | Bearer | Implemented On |
|---|--------------------|-------------------------------|:---:|---|
| 1 | GET /books | GET /api/books |  | Nov 12 |
| 2 | GET /books/{id} | GET /api/books/{id} |  | Nov 12 |
| 3 | GET /books/search | GET /api/books/search |  | Nov 14 |
| 4 | POST /books | POST /api/books |  | Nov 15 |
| 5 | PUT /books/{id} | PUT /api/books/{id} |  | Nov 15 |
| 6 | DELETE /books/{id} | DELETE /api/books/{id} |  | Nov 15 |
| 7 | POST /loans | POST /api/loans | * | Nov 20 |
| 8 | PUT /loans/{id}/return | PUT /api/loans/{id}/return | * | Nov 20 |
| 9 | GET /loans/user/{user_id} | GET /api/loans/user/{user_id} | * | Nov 22 |
| 10 | GET /loans/user/{user_id} | GET /api/loans/user/{user_id} | * | Nov 22 |

---

## Planned Work

Update this table as the work changes.

| # | Work | Module | Planned | Actual |
|---|---|---|---|---|
| 1 | Rebuild the 10 endpoints in Laravel with Eloquent | 2 | Oct 23 | Nov 22 |
| 2 | Sanctum login, logout, and 2 protected endpoints | 2 | Oct 30 | Nov 30 |
| 3 | cURL tests and HTML test client | 2 | Nov 6 | Dec 1 |
| 4 | Docker Compose with nginx, php, mysql | 3 | Nov 13 | Dec 3 |
| 5 | `setup.sh` tested in a fresh copy | 3 | Nov 20 | Dec 8 |
| 6 | Hugo pages converted from Project 1 | 3 | Nov 27 | Dec 10 |
| 7 | GitHub Actions publication and a second update | 3 | Dec 4 | Dec 11 |

---

## Project 2 Milestones

### Milestone 1: Laravel API and Tests (Module 2)

1. **What:** All endpoints, Eloquent models, migrations, seeders, Sanctum, and both test files work on my computer.
2. **When (Plan): Nov 20**  
3. **When (Actual): Nov 22**  
4. **Comment: Most of them worked right away! I had to do a bit of troubleshooting but overall went okay.**

---

### Milestone 2: Docker and One-Command Deployment (Module 3)

1. **What:** `bash setup.sh` builds and deploys nginx, php, and mysql from a fresh copy and ends with a passing smoke test.
2. **When (Plan): Nov 27**  
3. **When (Actual): Dec 3**  
4. **Comment: I had to do a lot of troubleshooting here, as the endpoints were not working with the script. I spent a ton of time fixing it, before getting an LLM to help me fix it (and even then it took forever)**

---

### Milestone 3: Hugo Site and GitHub Actions (Module 3)

1. **What:** Documentation converted to Hugo pages, built with `hugo --minify`, published through GitHub Actions, and updated a second time.
2. **When (Plan): Dec 4**  
3. **When (Actual): Dec 11**  
4. **Comment: I took a break, and then finished it up (I also studied for my finals)**
