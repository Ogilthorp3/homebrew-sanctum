// Loads a compiled GPU file (.metallib) and makes 1 kernel from it, as the brain does at its start.
// Exit 0: this macOS can use the file. Exit 1: it cannot, and the line says why. Exit 3: no GPU here.
import Foundation
import Metal

guard CommandLine.arguments.count == 2 else {
    print("usage: load-gpu-file FILE.metallib")
    exit(2)
}
guard let gpu = MTLCreateSystemDefaultDevice() else {
    print("this Mac shows no GPU")
    exit(3)
}
do {
    let library = try gpu.makeLibrary(URL: URL(fileURLWithPath: CommandLine.arguments[1]))
    // MLX compiles most kernels for the first use, but the plain ones are complete in the file.
    guard let name = library.functionNames.sorted().first(where: { $0.hasPrefix("arange") }),
          let kernel = library.makeFunction(name: name) else {
        print("the file has \(library.functionNames.count) kernels, and none with the name arange")
        exit(1)
    }
    let pipeline = try gpu.makeComputePipelineState(function: kernel)
    print("\(gpu.name) loads \(library.functionNames.count) kernels, and \(name) is ready "
        + "(\(pipeline.maxTotalThreadsPerThreadgroup) threads)")
} catch {
    print("\(gpu.name) cannot use the file: \(error.localizedDescription)")
    exit(1)
}
