import SwiftUI

struct WorkbenchView: View {
    @State private var projects: [ProjectSummary] = []
    @State private var todos: [TodoItem] = []
    @State private var newTodoText = ""
    @State private var selectedColumn = "all"
    @State private var projectsLoading = false
    @State private var todosLoading = false
    @State private var projectsError = ""
    @State private var todosError = ""
    @State private var addInFlight = false
    @State private var togglingIDs: Set<String> = []

    private let columns = ["all", "received", "started", "pending"]

    private var filteredTodos: [TodoItem] {
        if selectedColumn == "all" { return todos }
        return todos.filter { $0.column == selectedColumn }
    }

    var body: some View {
        List {
            projectsSection
            trackerSection
        }
        .accessibilityIdentifier("screen.workbench")
        .navigationTitle("Workbench")
        .refreshable { await loadAll() }
        .task { await loadAll() }
    }

    private var projectsSection: some View {
        Section("Projects") {
            if projectsLoading && projects.isEmpty {
                StatusStateView(icon: "folder.badge.questionmark", title: "Loading projects", message: "Syncing project list from KVN backend.")
            } else if !projectsError.isEmpty && projects.isEmpty {
                StatusStateView(icon: "exclamationmark.triangle", title: "Couldn't load projects", message: projectsError, tint: .red, actionTitle: "Retry") {
                    Task { await loadProjectsOnly() }
                }
            } else if projects.isEmpty {
                StatusStateView(icon: "folder", title: "No projects yet", message: "Create a project in the backend and refresh.", actionTitle: "Refresh") {
                    Task { await loadProjectsOnly() }
                }
            } else {
                ForEach(projects) { project in
                    NavigationLink {
                        ProjectFilesView(project: project)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(project.name).font(.headline)
                            Text("\(project.files.count) files")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                }
                if projectsLoading {
                    HStack(spacing: 8) {
                        ProgressView()
                            .controlSize(.small)
                        Text("Refreshing projects...")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    private var trackerSection: some View {
        Section("Todo Tracker") {
            Picker("Column", selection: $selectedColumn) {
                ForEach(columns, id: \.self) { column in
                    Text(columnLabel(column)).tag(column)
                }
            }
            .pickerStyle(.segmented)

            HStack {
                TextField("New task", text: $newTodoText)
                if addInFlight {
                    ProgressView()
                        .controlSize(.small)
                }
                Button("Add") { Task { await addTodo() } }
                    .disabled(newTodoText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || addInFlight)
            }

            if !todosError.isEmpty && !todos.isEmpty {
                Text(todosError).foregroundStyle(.red)
                Button("Retry Todos") { Task { await loadTodosOnly() } }
                    .font(.caption.weight(.semibold))
            }

            if todosLoading && todos.isEmpty {
                StatusStateView(icon: "list.bullet.rectangle", title: "Loading tracker", message: "Syncing todo items from tracker API.")
            } else if !todosError.isEmpty && todos.isEmpty {
                StatusStateView(icon: "exclamationmark.triangle", title: "Couldn't load tracker", message: todosError, tint: .red, actionTitle: "Retry") {
                    Task { await loadTodosOnly() }
                }
            } else if filteredTodos.isEmpty {
                StatusStateView(icon: "checklist", title: "No tasks here", message: emptyTrackerText)
            } else {
                ForEach(filteredTodos) { todo in
                    HStack {
                        Button {
                            Task { await toggleTodo(todo) }
                        } label: {
                            Image(systemName: todo.completed ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(todo.completed ? .green : .gray)
                        }
                        .buttonStyle(.plain)
                        .disabled(togglingIDs.contains(todo.id))

                        VStack(alignment: .leading, spacing: 3) {
                            Text(todo.text)
                            HStack(spacing: 8) {
                                Text(columnLabel(todo.column))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                if let currentStatus = todo.currentStatus, !currentStatus.isEmpty {
                                    Text(currentStatus)
                                        .font(.caption2.weight(.semibold))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(.gray.opacity(0.15), in: Capsule())
                                }
                            }
                        }

                        Spacer()

                        if togglingIDs.contains(todo.id) {
                            ProgressView()
                                .controlSize(.small)
                        }
                    }
                    .padding(.vertical, 2)
                }
                if todosLoading {
                    HStack(spacing: 8) {
                        ProgressView()
                            .controlSize(.small)
                        Text("Refreshing tracker...")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    private var emptyTrackerText: String {
        selectedColumn == "all" ? "No tasks yet. Add one to start tracking." : "No tasks in \(columnLabel(selectedColumn))."
    }

    private func columnLabel(_ value: String) -> String {
        switch value {
        case "received":
            return "Queued"
        case "started":
            return "In Progress"
        case "pending":
            return "Blocked"
        case "all":
            return "All"
        default:
            return value.capitalized
        }
    }

    private func loadAll() async {
        projectsLoading = true
        todosLoading = true
        projectsError = ""
        todosError = ""

        async let projectsResult = fetchProjects()
        async let todosResult = fetchTodos()

        do {
            projects = try await projectsResult
        } catch {
            projectsError = "Projects sync failed: \(error.localizedDescription)"
        }
        projectsLoading = false

        do {
            todos = try await todosResult
        } catch {
            todosError = "Tracker sync failed: \(error.localizedDescription)"
        }
        todosLoading = false
    }

    private func loadProjectsOnly() async {
        projectsError = ""
        projectsLoading = true
        defer { projectsLoading = false }
        do {
            projects = try await fetchProjects()
        } catch {
            projectsError = "Projects sync failed: \(error.localizedDescription)"
        }
    }

    private func loadTodosOnly() async {
        todosError = ""
        todosLoading = true
        defer { todosLoading = false }
        do {
            todos = try await fetchTodos()
        } catch {
            todosError = "Tracker sync failed: \(error.localizedDescription)"
        }
    }

    private func fetchProjects() async throws -> [ProjectSummary] {
        let request = try kvnRequest(path: "/api/projects")
        let (data, response) = try await URLSession.shared.data(for: request)
        try APITransport.validate(response: response, data: data, fallbackMessage: "Backend returned an error while loading projects.", endpoint: "/api/projects")
        return try JSONDecoder().decode(ProjectListResponse.self, from: data).projects
    }

    private func fetchTodos() async throws -> [TodoItem] {
        let request = try kvnRequest(path: "/api/todos")
        let (data, response) = try await URLSession.shared.data(for: request)
        try APITransport.validate(response: response, data: data, fallbackMessage: "Backend returned an error while loading todos.", endpoint: "/api/todos")
        return try JSONDecoder().decode([TodoItem].self, from: data)
    }

    private func addTodo() async {
        let text = newTodoText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !addInFlight else { return }

        addInFlight = true
        todosError = ""
        newTodoText = ""

        let optimistic = TodoItem(
            id: "optimistic-\(UUID().uuidString)",
            text: text,
            column: "received",
            currentStatus: "Saving...",
            completed: false
        )
        todos.insert(optimistic, at: 0)

        do {
            var req = try kvnRequest(path: "/api/todos")
            req.httpMethod = "POST"
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try JSONSerialization.data(withJSONObject: ["text": text, "column": "received"])
            let (data, response) = try await URLSession.shared.data(for: req)
            try APITransport.validate(response: response, data: data, fallbackMessage: "Could not create todo.", endpoint: "/api/todos")
            todos = try await fetchTodos()
        } catch {
            todos.removeAll { $0.id == optimistic.id }
            newTodoText = text
            todosError = "Add failed: \(error.localizedDescription)"
        }

        addInFlight = false
    }

    private func toggleTodo(_ todo: TodoItem) async {
        guard !togglingIDs.contains(todo.id) else { return }
        guard let index = todos.firstIndex(where: { $0.id == todo.id }) else { return }

        let previous = todos[index]
        todos[index] = TodoItem(
            id: previous.id,
            text: previous.text,
            column: previous.column,
            currentStatus: "Saving...",
            completed: !previous.completed
        )
        togglingIDs.insert(todo.id)
        todosError = ""

        do {
            var req = try kvnRequest(path: "/api/todos/\(todo.id)")
            req.httpMethod = "PATCH"
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try JSONSerialization.data(withJSONObject: ["completed": !todo.completed])
            let (data, response) = try await URLSession.shared.data(for: req)
            try APITransport.validate(response: response, data: data, fallbackMessage: "Could not update todo.", endpoint: "/api/todos/\(todo.id)")
            todos = try await fetchTodos()
        } catch {
            if let current = todos.firstIndex(where: { $0.id == previous.id }) {
                todos[current] = previous
            }
            todosError = "Update failed: \(error.localizedDescription)"
        }

        togglingIDs.remove(todo.id)
    }

    private func kvnRequest(path: String) throws -> URLRequest {
        var url = APIConfig.kvnAPIBaseURL
        url.append(path: path)
        var request = URLRequest(url: url)
        request.setValue(APIConfig.userId, forHTTPHeaderField: "x-user-id")
        return request
    }
}

struct ProjectFilesView: View {
    let project: ProjectSummary

    var body: some View {
        Group {
            if project.files.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "doc.text")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                    Text("No files yet")
                        .font(.headline)
                    Text("This project has no files yet.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding()
            } else {
                List(project.files, id: \.self) { file in
                    NavigationLink(file) {
                        ProjectFileDetailView(project: project.name, file: file)
                    }
                }
            }
        }
        .navigationTitle(project.name)
    }
}

struct ProjectFileDetailView: View {
    let project: String
    let file: String

    @State private var content = ""
    @State private var loading = false
    @State private var errorText = ""

    var body: some View {
        Group {
            if loading {
                ProgressView("Loading file...")
            } else if !errorText.isEmpty {
                VStack(spacing: 12) {
                    Text(errorText)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.red)
                    Button("Retry") { Task { await loadFile() } }
                }
                .padding()
            } else if content.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "doc")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                    Text("Empty file")
                        .font(.headline)
                    Text("This file is currently empty.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding()
            } else {
                ScrollView {
                    Text(content)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                        .padding()
                }
            }
        }
        .navigationTitle(file)
        .navigationBarTitleDisplayMode(.inline)
        .task { await loadFile() }
    }

    private func loadFile() async {
        loading = true
        errorText = ""
        defer { loading = false }
        do {
            var url = APIConfig.kvnAPIBaseURL
            url.append(path: "api")
            url.append(path: "projects")
            url.append(path: project)
            url.append(path: file)
            var request = URLRequest(url: url)
            request.setValue(APIConfig.userId, forHTTPHeaderField: "x-user-id")
            let (data, response) = try await URLSession.shared.data(for: request)
            try APITransport.validate(
                response: response,
                data: data,
                fallbackMessage: "Could not load project file.",
                endpoint: "/api/projects/\(project)/\(file)"
            )
            let decoded = try JSONDecoder().decode(ProjectFileResponse.self, from: data)
            content = decoded.content
        } catch {
            errorText = "File load failed: \(error.localizedDescription)"
            content = ""
        }
    }
}

private struct StatusStateView: View {
    let icon: String
    let title: String
    let message: String
    var tint: Color = .secondary
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(tint)
            Text(title)
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.semibold))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}
