# 📝 BlogAPI

**BlogAPI** is a simple and modern Ruby on Rails 8 JSON API designed for creating, reading, updating, and searching blog posts.  
It includes user authentication, custom serialization, and a clean structure for scalable development.

---

## ✨ Features

- 🔐 Authentication for creating and updating posts
- 📰 Public/private post visibility (`published: true/false`)
- 🔎 Full-text search on `title` and `content`
- 👤 Author serialization: includes name and email instead of raw `user_id`
- ✅ Request specs using RSpec and FactoryBot
- 🐛 Debugging with the new Ruby 3.2+ `debug` gem

---

## 🧰 Tech Stack

- **Ruby** 3.4.4  
- **Rails** 8.0.2  
- **SQLite3** for development and testing  
- **RSpec**, **FactoryBot**, **Shoulda Matchers**, **Faker**  
- **Authentication** (custom, with token-based access assumed)

---

## 📦 Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/your-username/blogapi.git
   cd blogapi
   ```

2. Install dependencies:

   ```bash
   bundle install
   ```

3. Set up the database:

   ```bash
   rails db:create db:migrate
   ```

4. Run the server:

   ```bash
   rails s
   ```

---

## 🚀 API Endpoints

### 📍 GET `/posts`

Returns all published posts.
Supports optional search:

```
/posts?search=rails
```

### 📍 GET `/posts/:id`

Returns a post if it's published or if it belongs to the authenticated user.

### 📍 POST `/posts` (authenticated)

Creates a new post for the current user.

```json
{
  "title": "Hello world",
  "content": "This is my first post.",
  "published": true
}
```

### 📍 PUT `/posts/:id` (authenticated)

Updates a post **owned** by the current user.

---

## 🔐 Authentication

Add the user's token to your request headers:

```http
Authorization: Bearer <user_token>
```

You must be authenticated to `POST` or `PUT` a post.

---

## 🧪 Run tests

```bash
bundle exec rspec
```

---

## 📁 Project Structure Highlights

* `PostSearchService` for search logic
* `Post#as_json` overrides default serialization to include the author's data
* Controller handles conditional rendering based on authentication and publication status

---

## 👤 Author

Developed by Eder Rocca
License: MIT

---

## 🧠 Notes

* You can use `debugger` or `binding.break` in any controller or test to pause execution and inspect variables.
* This project uses native Rails serialization (no ActiveModelSerializer or JBuilder).

---
