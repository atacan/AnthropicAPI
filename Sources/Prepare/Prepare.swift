
@main
struct PrepareMain {
    static func main() {
        do {
            try runCommand("make generate-openapi")
        } catch {
            print("Error: \(error)")
        }
    }
}