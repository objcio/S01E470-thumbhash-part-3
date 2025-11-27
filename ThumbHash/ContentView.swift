//

import SwiftUI
import Charts

struct ContentView: View {
    @State var input = "1,2,3,4\n5,6,7,8\n9,10,11,12\n15,16,17,18"
    @State var keep: Double = 4

    var encoded: [[Double]] {
        dctEncode2D(input: matrix)
    }

    var lossyEncoded: [[Double]] {
        var enc = encoded
        for row in 0..<enc.count {
            for column in 0..<enc[row].count {
                if column >= Int(keep) || row >= Int(keep) {
                    enc[row][column] = 0
                }
            }
        }
        return enc
    }

    var matrix: [[Double]] {
        input.split(separator: "\n").map {
            $0.split(separator: ",").map { Double($0)! }
        }
    }


    var body: some View {
        TextEditor(text: $input)
        Slider(value: $keep, in: 0...4)
        TextEditor(text: .constant("\(encoded.map { $0.map { $0.rounded() }})"))
        TextEditor(text: .constant("\(lossyEncoded.map { $0.map { $0.rounded() }})"))
        TextEditor(text: .constant("\(dctDecode2D(input: lossyEncoded).map { $0.map { $0 }})"))
    }
}

struct ContentView1D: View {
    @State var input = "1,2,3,4,5,6,7,8"
    @State var throwAway = 0

    var values: [Double] {
        input.split(separator: ",").compactMap { Double($0) }
    }

    var encoded: [Double] {
        dctEncode(input: values)
    }

    var decoded: [Double] {
        let e = encoded
        let keep = encoded.count-throwAway

        return dctDecode(coefficients: encoded.prefix(keep) + Array(repeating: 0, count: throwAway))
    }

    var body: some View {
        VStack {
            TextField("Values", text: $input)
            Stepper(value: $throwAway, label: { Text("Throw away \(throwAway) values")})
            Text("Keeping: \(values.count - throwAway) values")
            Chart {
                ForEach(Array(values.enumerated()), id: \.offset) { index, value in
                    LineMark(x: .value("Index", index), y: .value("Value", value))
                    PointMark(x: .value("Index", index), y: .value("Value", value))
                }
                ForEach(Array(decoded.enumerated()), id: \.offset) { index, value in
                    LineMark(x: .value("Index", index), y: .value("Value", value), series: .value("Decoded", "Decoded"))
                        .foregroundStyle(.orange)
                    PointMark(x: .value("Index", index), y: .value("Value", value))
                        .foregroundStyle(.orange)
                }
            }
            Chart {
                ForEach(Array(encoded.enumerated()), id: \.offset) { index, value in
                    LineMark(x: .value("Index", index), y: .value("Value", value))
                    PointMark(x: .value("Index", index), y: .value("Value", value))
                }
            }
        }
        .padding()
    }
}

func dctEncode(input: [Double]) -> [Double] {
    var output: [Double] = []
    for coefficientIdx in 0..<input.count {
        var sum: Double = 0
        for (idx, value) in input.enumerated() {
            let multiplier = cos(.pi/Double(input.count) * (Double(idx) + 0.5) * Double(coefficientIdx))
            sum += value * multiplier
        }
        let scale = coefficientIdx == 0 ? sqrt(1/Double(input.count)) : sqrt(2/Double(input.count))
        output.append(sum * scale)
    }
    return output
}

func dctDecode(coefficients: [Double]) -> [Double] {
    var output: [Double] = []
    for idx in 0..<coefficients.count {
        var sum: Double = 0
        for (coefficientIdx, coefficient) in coefficients.enumerated() {
            let scale = coefficientIdx == 0 ? sqrt(1/Double(coefficients.count)) : sqrt(2/Double(coefficients.count))
            sum += scale * coefficient * cos(.pi/Double(coefficients.count) * (Double(idx) + 0.5) * Double(coefficientIdx))
        }
        output.append(sum)
    }
    return output
}

func dctEncode2D(input: [[Double]]) -> [[Double]] {
    guard !input.isEmpty else { return input }
    var output = input.map { dctEncode(input: $0) }
    let columns = input[0].count
    let rows = input.count
    assert(columns == rows) // for now assume square matrix
    for column in 0..<columns {
        let columnData = input.map { row in row[column] }
        let newColumnData = dctEncode(input: columnData)
        for row in 0..<rows {
            output[row][column] = newColumnData[row]
        }
    }
    return output
}

func dctDecode2D(input: [[Double]]) -> [[Double]] {
    guard !input.isEmpty else { return input }
    var output = input.map { dctDecode(coefficients: $0) }
    let columns = input[0].count
    let rows = input.count
    assert(columns == rows) // for now assume square matrix
    for column in 0..<columns {
        let columnData = input.map { row in row[column] }
        let newColumnData = dctDecode(coefficients: columnData)
        for row in 0..<rows {
            output[row][column] = newColumnData[row]
        }
    }
    return output
}


#Preview {
    ContentView()
}
