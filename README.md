# TaskForge Backend 🚀

> Open-source task management platform for developers, small teams, startups and freelancers.

[![Java](https://img.shields.io/badge/Java-21-orange.svg)](https://openjdk.java.net/)
[![Spring Boot](https://img.shields.io/badge/Spring%20Boot-4.0.2-brightgreen.svg)](https://spring.io/projects/spring-boot)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-blue.svg)](https://www.postgresql.org/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

TaskForge is a lightweight alternative to Jira, built specifically for developers who want simplicity without sacrificing functionality. Unlike enterprise tools, TaskForge focuses on essential features that small teams actually use.

## ✨ Features

- 🎯 **Kanban Board** - Visual task management with drag & drop
- 👥 **Multi-project Support** - Unlimited projects and team members
- 🔐 **Secure Authentication** - JWT-based auth with role-based access control
- 🏷️ **Labels & Filters** - Organize tasks with custom labels and advanced filters
- 💬 **Comments & Activity Log** - Track all changes and collaborate with team
- 📧 **Email Notifications** - Password reset and email verification
- 🔍 **Advanced Search** - Find tasks quickly by ID, title, or filters
- 🌐 **RESTful API** - Well-documented API with Swagger/OpenAPI
- 🐳 **Docker Ready** - Easy deployment with Docker Compose

## 🛠️ Tech Stack

- **Backend:** Spring Boot 4.0.2, Java 21
- **Database:** PostgreSQL 16
- **Security:** Spring Security 6, JWT (jjwt)
- **ORM:** Spring Data JPA + Hibernate
- **Migrations:** Flyway
- **API Docs:** Springdoc OpenAPI (Swagger)
- **Testing:** JUnit 5, Mockito, Testcontainers
- **Build Tool:** Maven 3.9+

## 🚀 Quick Start

### Prerequisites

- Java 21 (LTS)
- Maven 3.9+
- Docker & Docker Compose
- PostgreSQL 16 (or use Docker)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/taskforge-backend.git
   cd taskforge-backend
   ```

2. **Start PostgreSQL and MailHog (Docker)**
   ```bash
   docker-compose up -d
   ```

3. **Configure environment variables**
   ```bash
   cp .env.example .env
   nano .env  # Edit JWT_SECRET and other configs
   ```

4. **Run database migrations**
   ```bash
   mvn flyway:migrate
   ```

5. **Build and run the application**
   ```bash
   mvn spring-boot:run
   ```

6. **Access the application**
    - API: http://localhost:8096
    - Swagger UI: http://localhost:8096/swagger-ui.html
    - MailHog (email testing): http://localhost:8025

## 📋 API Documentation

Once the application is running, visit:

- **Swagger UI:** http://localhost:8096/swagger-ui.html
- **OpenAPI JSON:** http://localhost:8096/v3/api-docs

### Key Endpoints

```
POST   /api/auth/register          # Register new user
POST   /api/auth/login             # Login and get JWT token
POST   /api/auth/refresh           # Refresh access token
GET    /api/projects               # List all projects
POST   /api/projects               # Create new project
GET    /api/projects/{id}/tasks    # List tasks in project
POST   /api/projects/{id}/tasks    # Create new task
PUT    /api/tasks/{id}             # Update task
DELETE /api/tasks/{id}             # Delete task
```

## 🔧 Development

### Running Tests

```bash
# Run all tests
mvn test

# Run with coverage
mvn test jacoco:report

# Integration tests only
mvn verify -Dtest=**/*IT
```

### Database Management

```bash
# Access PostgreSQL
docker-compose exec postgres psql -U postgres -d taskforge

# Create migration
# Add new file in src/main/resources/db/migration/
# Example: V2__add_user_avatar.sql

# Run migrations
mvn flyway:migrate

# Check migration status
mvn flyway:info

# Rollback (clean - DANGER!)
mvn flyway:clean
```

### Hot Reload

Spring Boot DevTools is included for hot reload during development.

Just save your Java files and the application will restart automatically.

## 🐳 Docker

### Build Docker Image

```bash
docker build -t taskforge-backend:latest .
```

### Run with Docker Compose

```bash
# Development mode (PostgreSQL + MailHog only)
docker-compose up -d

# Full stack (PostgreSQL + MailHog + Backend)
docker-compose --profile full up -d

# With pgAdmin
docker-compose --profile tools up -d
```

## 🌍 Deployment

### Digital Ocean (Recommended)

1. **Setup Managed PostgreSQL Database**
2. **Deploy via Docker Droplet or App Platform**
3. **Configure environment variables**
4. **Setup SSL/TLS certificate**

See [DEPLOYMENT.md](docs/DEPLOYMENT.md) for detailed instructions.

## 🔐 Security

- ✅ JWT token-based authentication
- ✅ BCrypt password hashing (strength 12)
- ✅ Rate limiting on auth endpoints
- ✅ Account lockout after failed login attempts
- ✅ HTTPS only in production
- ✅ CORS configuration
- ✅ SQL injection prevention
- ✅ XSS protection

**Important:** Always change `JWT_SECRET` in production!

```bash
# Generate strong secret
openssl rand -base64 64
```

## 📝 Project Structure

```
taskforge-backend/
├── src/
│   ├── main/
│   │   ├── java/com/taskforge/
│   │   │   ├── auth/              # Authentication & JWT
│   │   │   ├── project/           # Project management
│   │   │   ├── task/              # Task management
│   │   │   ├── user/              # User management
│   │   │   ├── common/            # Shared utilities
│   │   │   │   ├── config/        # Spring configuration
│   │   │   │   ├── security/      # Security filters
│   │   │   │   └── exception/     # Global exception handlers
│   │   │   └── TaskForgeApplication.java
│   │   └── resources/
│   │       ├── application.yml
│   │       ├── application-dev.yml
│   │       ├── application-prod.yml
│   │       └── db/migration/      # Flyway SQL migrations
│   └── test/
│       └── java/com/taskforge/    # Unit & integration tests
├── docker-compose.yml
├── Dockerfile
├── pom.xml
└── README.md
```

## 🤝 Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) for details.

### Development Workflow

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Style

- Follow standard Java conventions
- Use Lombok to reduce boilerplate
- Write meaningful commit messages
- Add unit tests for new features
- Update documentation

## 🧪 Testing Strategy

- **Unit Tests:** Service layer logic
- **Integration Tests:** API endpoints with Testcontainers
- **Security Tests:** Authentication & authorization
- **Code Coverage:** Minimum 70% (enforced by JaCoCo)

## 📊 Monitoring

- **Spring Boot Actuator:** http://localhost:8096/actuator
- **Health Check:** http://localhost:8096/actuator/health
- **Metrics:** http://localhost:8096/actuator/metrics

## 🐛 Troubleshooting

### Common Issues

**Database connection failed:**
```bash
# Check if PostgreSQL is running
docker-compose ps postgres

# Check logs
docker-compose logs postgres
```

**Port 8080 already in use:**
```bash
# Find process using port 8080 (macOS)
lsof -i :8080

# Kill the process
kill -9 <PID>
```

**Tests failing:**
```bash
# Clean and rebuild
mvn clean install

# Skip tests temporarily
mvn install -DskipTests
```

See [TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) for more.

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Spring Boot team for the excellent framework
- Testcontainers for making integration testing easy
- MailHog for email testing during development

## 📞 Support

- 🐛 **Issues:** [GitHub Issues](https://github.com/botelja/taskforge-backend/issues)
- 💬 **Discussions:** [GitHub Discussions](https://github.com/botelja/taskforge-backend/discussions)
- 📧 **Email:** support@taskforge.dev (example)

## 🗺️ Roadmap

- [ ] Core task management (MVP)
- [ ] JWT authentication
- [ ] Kanban board
- [ ] Sprint planning & tracking
- [ ] Time tracking
- [ ] File attachments
- [ ] Real-time notifications (WebSocket)
- [ ] Mobile app (React Native)
- [ ] Integrations (GitHub, Slack)

---

**Made with ❤️ by developers, for developers**

⭐ Star this repo if you find it useful!