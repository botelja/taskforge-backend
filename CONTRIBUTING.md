# Contributing to TaskForge

Thank you for considering contributing to TaskForge! 🎉

## 📋 Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Development Setup](#development-setup)
- [How to Contribute](#how-to-contribute)
- [Coding Guidelines](#coding-guidelines)
- [Commit Messages](#commit-messages)
- [Pull Request Process](#pull-request-process)
- [Testing](#testing)

## 📜 Code of Conduct

This project follows a Code of Conduct. By participating, you are expected to uphold this code. Please be respectful and constructive.

## 🚀 Getting Started

1. Fork the repository on GitHub
2. Clone your fork locally
3. Create a new branch for your feature
4. Make your changes
5. Push to your fork
6. Submit a pull request

## 💻 Development Setup

### Prerequisites

- Java 21 (OpenJDK recommended)
- Maven 3.9+
- Docker & Docker Compose
- IntelliJ IDEA (recommended) or any Java IDE
- Git

### Local Setup

```bash
# Clone your fork
git clone https://github.com/botelja/taskforge-backend.git
cd taskforge-backend

# Add upstream remote
git remote add upstream https://github.com/ORIGINAL_OWNER/taskforge-backend.git

# Start dependencies
docker-compose up -d

# Copy environment file
cp .env.example .env

# Run migrations
mvn flyway:migrate

# Run the application
mvn spring-boot:run
```

### IntelliJ IDEA Setup

1. **Import Project:**
    - File → Open → Select `pom.xml`
    - Import as Maven project

2. **Configure Java 21:**
    - File → Project Structure → Project SDK → Select Java 21

3. **Enable Annotation Processing (for Lombok):**
    - Preferences → Build → Compiler → Annotation Processors
    - Check "Enable annotation processing"

4. **Install Plugins (Recommended):**
    - Lombok
    - Docker
    - Database Tools

5. **Run Configuration:**
    - Run → Edit Configurations → Add New → Spring Boot
    - Main class: `com.taskforge.TaskForgeApplication`
    - Active profiles: `dev`

## 🤝 How to Contribute

### Reporting Bugs

1. Check if the bug has already been reported in [Issues](https://github.com/botelja/taskforge-backend/issues)
2. If not, create a new issue with:
    - Clear title and description
    - Steps to reproduce
    - Expected vs actual behavior
    - Environment details (OS, Java version, etc.)
    - Screenshots if applicable

### Suggesting Features

1. Check [Discussions](https://github.com/botelja/taskforge-backend/discussions) first
2. Create a new discussion or issue with:
    - Clear use case
    - Why this feature is needed
    - Possible implementation approach

### Code Contributions

1. **Pick an Issue:**
    - Look for issues labeled `good first issue` or `help wanted`
    - Comment on the issue to let others know you're working on it

2. **Create a Branch:**
   ```bash
   git checkout -b feature/your-feature-name
   # or
   git checkout -b fix/bug-description
   ```

3. **Make Changes:**
    - Write clean, readable code
    - Follow coding guidelines (below)
    - Add tests for new features
    - Update documentation

4. **Commit:**
   ```bash
   git add .
   git commit -m "feat: add amazing feature"
   ```

5. **Push:**
   ```bash
   git push origin feature/your-feature-name
   ```

6. **Create Pull Request:**
    - Go to GitHub and create a PR
    - Fill in the PR template
    - Link related issues

## 📝 Coding Guidelines

### Java Code Style

- **Follow Java conventions:**
    - Class names: `PascalCase`
    - Methods/variables: `camelCase`
    - Constants: `UPPER_SNAKE_CASE`

- **Use Lombok to reduce boilerplate:**
  ```java
  @Data
  @NoArgsConstructor
  @AllArgsConstructor
  @Builder
  public class Task {
      private UUID id;
      private String title;
  }
  ```

- **Meaningful names:**
  ```java
  // Good
  public Task findTaskById(UUID taskId) { }
  
  // Bad
  public Task get(UUID id) { }
  ```

- **Keep methods small:**
    - One method should do one thing
    - Max 20-30 lines per method
    - Extract complex logic into separate methods

### Spring Boot Best Practices

- **Use constructor injection (not @Autowired):**
  ```java
  @Service
  @RequiredArgsConstructor
  public class TaskService {
      private final TaskRepository taskRepository;
  }
  ```

- **Use DTOs for API requests/responses:**
  ```java
  public record CreateTaskRequest(
      @NotBlank String title,
      String description
  ) {}
  ```

- **Proper exception handling:**
  ```java
  @RestControllerAdvice
  public class GlobalExceptionHandler {
      @ExceptionHandler(TaskNotFoundException.class)
      public ResponseEntity<ErrorResponse> handleTaskNotFound(TaskNotFoundException ex) {
          // Handle error
      }
  }
  ```

- **Use @Transactional wisely:**
  ```java
  @Transactional(readOnly = true)
  public List<Task> findAllTasks() { }
  
  @Transactional
  public Task createTask(CreateTaskRequest request) { }
  ```

### Database

- **Always use Flyway migrations:**
  ```sql
  -- V3__add_task_priority.sql
  ALTER TABLE tasks ADD COLUMN priority VARCHAR(20) DEFAULT 'MEDIUM';
  ```

- **Never modify existing migrations**
- **Use database constraints:**
  ```sql
  ALTER TABLE tasks ADD CONSTRAINT fk_task_project 
    FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE;
  ```

### Security

- **Never commit secrets:**
    - Use environment variables
    - Add to `.gitignore`

- **Validate all inputs:**
  ```java
  public record LoginRequest(
      @NotBlank @Email String email,
      @NotBlank @Size(min = 8) String password
  ) {}
  ```

- **Use @PreAuthorize for authorization:**
  ```java
  @PreAuthorize("hasRole('ADMIN')")
  public void deleteProject(UUID id) { }
  ```

## 💬 Commit Messages

Follow [Conventional Commits](https://www.conventionalcommits.org/):

### Format
```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc.)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Build process, dependencies, etc.

### Examples
```bash
feat(auth): add JWT refresh token rotation
fix(tasks): resolve null pointer in task assignment
docs(readme): update installation instructions
refactor(project): extract project service methods
test(auth): add integration tests for login flow
chore(deps): upgrade Spring Boot to 4.0.2
```

## 🔄 Pull Request Process

1. **Before submitting:**
    - [ ] Code builds without errors: `mvn clean install`
    - [ ] All tests pass: `mvn test`
    - [ ] Code coverage is acceptable: `mvn jacoco:report`
    - [ ] No linting errors
    - [ ] Documentation updated (if needed)
    - [ ] CHANGELOG.md updated (if applicable)

2. **PR Title:**
    - Use conventional commit format
    - Example: `feat(kanban): add drag and drop support`

3. **PR Description:**
    - What: Describe the changes
    - Why: Explain the motivation
    - How: Briefly explain the approach
    - Link related issues: `Closes #123`

4. **Code Review:**
    - Be open to feedback
    - Address review comments
    - Update your PR branch if needed

5. **Merging:**
    - PRs require approval from at least 1 maintainer
    - All CI checks must pass
    - Merge conflicts must be resolved

## 🧪 Testing

### Writing Tests

- **Unit tests for service layer:**
  ```java
  @ExtendWith(MockitoExtension.class)
  class TaskServiceTest {
      @Mock
      private TaskRepository taskRepository;
      
      @InjectMocks
      private TaskService taskService;
      
      @Test
      void shouldCreateTask() {
          // Given
          CreateTaskRequest request = new CreateTaskRequest("Test Task", null);
          
          // When
          Task task = taskService.createTask(request);
          
          // Then
          assertNotNull(task.getId());
          assertEquals("Test Task", task.getTitle());
      }
  }
  ```

- **Integration tests for API endpoints:**
  ```java
  @SpringBootTest
  @AutoConfigureMockMvc
  class TaskControllerIT {
      @Autowired
      private MockMvc mockMvc;
      
      @Test
      void shouldCreateTask() throws Exception {
          mockMvc.perform(post("/api/tasks")
                  .contentType(MediaType.APPLICATION_JSON)
                  .content("{\"title\":\"Test Task\"}"))
              .andExpect(status().isCreated())
              .andExpect(jsonPath("$.title").value("Test Task"));
      }
  }
  ```

### Running Tests

```bash
# All tests
mvn test

# Specific test class
mvn test -Dtest=TaskServiceTest

# Integration tests only
mvn verify -Dtest=**/*IT

# With coverage
mvn test jacoco:report
open target/site/jacoco/index.html
```

### Test Coverage

- Minimum coverage: 70%
- Focus on:
    - Service layer logic
    - API endpoints
    - Security/authorization
    - Edge cases and error handling

## 📚 Documentation

- **Update README.md** if you change:
    - Setup instructions
    - API endpoints
    - Configuration

- **Update API docs** (comments) if you:
    - Add new endpoints
    - Change request/response formats

- **Add JavaDoc** for:
    - Public APIs
    - Complex methods
    - Non-obvious logic

## ❓ Questions?

- **Slack/Discord:** [Link if available]
- **GitHub Discussions:** Ask questions
- **Email:** support@taskforge.dev

---

Thank you for contributing! 🙏