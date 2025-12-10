import SwiftUI
import Charts

struct ExpenseRecord: Identifiable, Codable {
    var id = UUID()
    let category: String
    let amount: Double
    let date: Date
    let notes: String
    let type: String
}

class ExpenseViewModel: ObservableObject {
    @Published var incomeRecords: [ExpenseRecord] = []
    @Published var expenseRecords: [ExpenseRecord] = []
    
    init() {
        loadRecordsFromJSON()
    }
    
    func addRecord(category: String, amount: Double, date: Date, notes: String, type: String, isIncome: Bool) {
        let newRecord = ExpenseRecord(category: category, amount: amount, date: date, notes: notes, type: type)
        if isIncome {
            incomeRecords.append(newRecord)
        } else {
            expenseRecords.append(newRecord)
        }
        saveRecordsToJSON()
    }
    
    func filterIncomeRecords(byMonth month: Int) -> [ExpenseRecord] {
        let filteredRecords = incomeRecords.filter { Calendar.current.component(.month, from: $0.date) == month }
        return filteredRecords.sorted { $0.date < $1.date }
    }
    
    func filterExpenseRecords(byMonth month: Int) -> [ExpenseRecord] {
        let filteredRecords = expenseRecords.filter { Calendar.current.component(.month, from: $0.date) == month }
        return filteredRecords.sorted { $0.date < $1.date }
    }
    
    private func saveRecordsToJSON() {
        do {
            let allRecords = incomeRecords + expenseRecords
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(allRecords)
            
            let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            let fileURL = documentsURL.appendingPathComponent("expense_records.json")
            
            try data.write(to: fileURL)
            print("已保存記錄至: \(fileURL)")
        } catch {
            print("保存記錄失敗: \(error.localizedDescription)")
        }
    }
    
    private func loadRecordsFromJSON() {
        let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileURL = documentsURL.appendingPathComponent("expense_records.json")
        
        do {
            let data = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let allRecords = try decoder.decode([ExpenseRecord].self, from: data)
            
            // 清空當前的記錄
            incomeRecords.removeAll()
            expenseRecords.removeAll()
            
            // 根據 type 區分收入和支出記錄
            for record in allRecords {
                if record.category == "income" {
                    incomeRecords.append(record)
                } else {
                    expenseRecords.append(record)
                }
            }
            
        } catch {
            print("加載記錄失敗: \(error.localizedDescription)")
        }
    }
}

struct ContentView: View {
    var body: some View {
        NavigationView {
            ZStack {
                Image("Background")
                    .resizable()
                    .scaledToFill()
                    .edgesIgnoringSafeArea(.all)
                    .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                
                VStack {
                    Text("Welcome to the accounting APP!")
                        .font(.title)
                        .fontWeight(.heavy)
                        .foregroundColor(Color.black)
                        .padding()
                    
                    NavigationLink(destination: SecondView().navigationBarBackButtonHidden(true)) {
                        Image("start")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 150, height: 150)
                            .padding()
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }
}

struct SecondView: View {
    @StateObject private var viewModel = ExpenseViewModel()
    
    let columns = [
        GridItem(.flexible(minimum: 100, maximum: .infinity))
    ]
    
    var body: some View {
        ZStack {
            Image("Background")
                .resizable()
                .scaledToFill()
                .edgesIgnoringSafeArea(.all)
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
            
            VStack(spacing: 20) {
                LazyVGrid(columns: columns, spacing: 20) {
                    NavigationLink(destination: AddIncomeView(viewModel: viewModel)) {
                        FeatureButton(imageName: "plus.circle.fill", text: "新增收入支出款項")
                    }
                    
                    NavigationLink(destination: HistoryView(viewModel: viewModel)) {
                        FeatureButton(imageName: "clock.fill", text: "歷史紀錄")
                    }
                    
                    NavigationLink(destination: MonthlySumView(viewModel: viewModel)) {
                        FeatureButton(imageName: "calendar", text: "月度總結")
                    }
                    
                    NavigationLink(destination: StatisticsView(viewModel: viewModel)) {
                        FeatureButton(imageName: "chart.bar.fill", text: "數據統計分析")
                    }
                }
                .padding()
            }
        }
        .navigationBarHidden(true)
    }
}

struct FeatureButton: View {
    let imageName: String
    let text: String
    
    var body: some View {
        HStack {
            Image(systemName: imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 50, height: 50)
                .foregroundColor(.gray)
            Text(text)
                .font(.title)
                .foregroundColor(.black)
                .lineLimit(1)
                .truncationMode(.tail)
                .padding(.leading, 10)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
    }
}

struct AddIncomeView: View {
    @ObservedObject var viewModel: ExpenseViewModel
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image("Background")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        Text("新增收入")
                            .font(.title)
                            .fontWeight(.heavy)
                            .foregroundColor(.black)
                        LazyVGrid(columns: [GridItem(.flexible(minimum: 100, maximum: .infinity)), GridItem(.flexible(minimum: 100, maximum: .infinity))], spacing: 20) {
                            NavigationLink(destination: ExpenseInputView(title: "薪水", category: "income", viewModel: viewModel, isIncome: true)) {
                                VStack {
                                    Image("salary")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 75, height: 75)
                                    Text("薪水")
                                        .font(.title2)
                                        .foregroundColor(.black)
                                }
                            }
                            NavigationLink(destination: ExpenseInputView(title: "其他", category: "income", viewModel: viewModel, isIncome: true)) {
                                VStack {
                                    Image("add-button")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 75, height: 75)
                                        .foregroundColor(.gray)
                                    Text("其他")
                                        .font(.title2)
                                        .foregroundColor(.black)
                                }
                            }
                        }
                        .padding()
                        
                        Divider()
                        
                        Text("新增支出")
                            .font(.title)
                            .fontWeight(.heavy)
                            .foregroundColor(.black)
                        
                        LazyVGrid(columns: [GridItem(.flexible(minimum: 100, maximum: .infinity)), GridItem(.flexible(minimum: 100, maximum: .infinity))], spacing: 20) {
                            NavigationLink(destination: ExpenseInputView(title: "餐飲", category: "expense", viewModel: viewModel, isIncome: false)) {
                                VStack {
                                    Image("restaurant")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 75, height: 75)
                                    Text("餐飲")
                                        .font(.title2)
                                        .foregroundColor(.black)
                                }
                            }
                            NavigationLink(destination: ExpenseInputView(title: "住宿", category: "expense", viewModel: viewModel, isIncome: false)) {
                                VStack {
                                    Image("home")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 75, height: 75)
                                    Text("住宿")
                                        .font(.title2)
                                        .foregroundColor(.black)
                                }
                            }
                            NavigationLink(destination: ExpenseInputView(title: "交通", category: "expense", viewModel: viewModel, isIncome: false)) {
                                VStack {
                                    Image("train")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 75, height: 75)
                                    Text("交通")
                                        .font(.title2)
                                        .foregroundColor(.black)
                                }
                            }
                            NavigationLink(destination: ExpenseInputView(title: "娛樂", category: "expense", viewModel: viewModel, isIncome: false)) {
                                VStack {
                                    Image("game-controller")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 75, height: 75)
                                    Text("娛樂")
                                        .font(.title2)
                                        .foregroundColor(.black)
                                }
                                
                            }
                            NavigationLink(destination: ExpenseInputView(title: "信用卡", category: "expense", viewModel: viewModel, isIncome: false)) {
                                VStack {
                                    Image("credit-cards")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 75, height: 75)
                                    Text("信用卡")
                                        .font(.title2)
                                        .foregroundColor(.black)
                                }
                            }
                            NavigationLink(destination: ExpenseInputView(title: "治裝費", category: "expense", viewModel: viewModel, isIncome: false)) {
                                VStack {
                                    Image("hood")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 75, height: 75)
                                    Text("治裝費")
                                        .font(.title2)
                                        .foregroundColor(.black)
                                }
                            }
                            NavigationLink(destination: ExpenseInputView(title: "送禮", category: "expense", viewModel: viewModel, isIncome: false)) {
                                VStack {
                                    Image("gift-box")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 75, height: 75)
                                    Text("送禮")
                                        .font(.title2)
                                        .foregroundColor(.black)
                                }
                            }
                            NavigationLink(destination: ExpenseInputView(title: "情侶", category: "expense", viewModel: viewModel, isIncome: false)) {
                                VStack {
                                    Image("couple")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 75, height: 75)
                                    Text("情侶")
                                        .font(.title2)
                                        .foregroundColor(.black)
                                }
                            }
                            NavigationLink(destination: ExpenseInputView(title: "其他", category: "expense", viewModel: viewModel, isIncome: false)) {
                                VStack {
                                    Image("add-button")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 75, height: 75)
                                    Text("其他")
                                        .font(.title2)
                                        .foregroundColor(.black)
                                }
                            }
                        }
                        Spacer()
                        Spacer()
                        Spacer()
                        Spacer()
                    }
                }
            }
        }
        .navigationTitle("新增收入/支出")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ExpenseInputView: View {
    @Environment(\.presentationMode) var presentationMode
    var title: String
    var category: String
    @ObservedObject var viewModel: ExpenseViewModel
    var isIncome: Bool
    
    @State private var amount: String = ""
    @State private var date = Date()
    @State private var notes: String = ""
    
    var body: some View {
        Form {
            Section(header: Text(title)) {
                DatePicker("時間", selection: $date, displayedComponents: .date)
            
                TextField("金額", text: $amount)
                    .keyboardType(.decimalPad)
                
                TextField("備註", text: $notes)
            }
            
            Button(action: {
                if let amount = Double(amount) {
                        viewModel.addRecord(category: category, amount: amount, date: date, notes: notes, type: title, isIncome: isIncome)
                        
                        presentationMode.wrappedValue.dismiss()
                    }
            }) {
                Text("新增")
                    .font(.title)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding()
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)

    }
}

struct HistoryView: View {
    @ObservedObject var viewModel: ExpenseViewModel
    @State private var selectedMonth = Calendar.current.component(.month, from: Date())
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy/MM/dd"
        return formatter
    }
    
    var body: some View {
        VStack{
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(1 ..< 13, id: \.self) { month in
                    Text("\(month)月")
                        .frame(width: 50, height: 50)
                        .background(selectedMonth == month ? Color.blue : Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                        .onTapGesture {
                            selectedMonth = month
                        }
                }
            }
                .padding()
            
            .background(
                Image("Background")
                    .resizable()
                    .scaledToFill()
                    .edgesIgnoringSafeArea(.all)
                    .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
            )
            
            List {
                Section(header: Text("收入")) {
                    ForEach(viewModel.filterIncomeRecords(byMonth: selectedMonth)) { record in
                        VStack(alignment: .leading) {
                            Text(dateFormatter.string(from: record.date))
                            Text("\(record.type): \(record.category): $\(record.amount, specifier: "%.2f")")
                            Text(record.notes)
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                }
                Section(header: Text("支出")) {
                    ForEach(viewModel.filterExpenseRecords(byMonth: selectedMonth)) { record in
                        VStack(alignment: .leading) {
                            Text(dateFormatter.string(from: record.date))
                            Text("\(record.type): \(record.category): $\(record.amount, specifier: "%.2f")")
                            Text(record.notes)
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                }
            }
        }
        .navigationTitle("歷史紀錄")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct MonthlySumView: View {
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    @ObservedObject var viewModel: ExpenseViewModel
    @State private var selectedMonth = Calendar.current.component(.month, from: Date())
    
    var body: some View {
        VStack {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(1 ..< 13, id: \.self) { month in
                    Text("\(month)月")
                        .frame(width: 50, height: 50)
                        .background(selectedMonth == month ? Color.blue : Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                        .onTapGesture {
                            selectedMonth = month
                        }
                }
            }
            .background(
                Image("Background")
                    .resizable()
                    .scaledToFill()
                    .edgesIgnoringSafeArea(.all)
                    .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
            )
            
            List {
                Section(header: Text("收入")) {
                    Text("總收入: $\(totalIncome(for: selectedMonth), specifier: "%.2f")")
                }
                Section(header: Text("支出")) {
                    Text("總支出: $\(totalExpense(for: selectedMonth), specifier: "%.2f")")
                }
                Section(header: Text("淨收入")){
                    Text("淨收入: $\(netIncome(for: selectedMonth), specifier: "%.2f")")
                }
            }
        }
        .navigationTitle("月度總結")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func totalIncome(for month: Int) -> Double {
        let records = viewModel.filterIncomeRecords(byMonth: month)
        return records.reduce(0.0) { $0 + $1.amount }
    }
    
    private func totalExpense(for month: Int) -> Double {
        let records = viewModel.filterExpenseRecords(byMonth: month)
        return records.reduce(0.0) { $0 + $1.amount }
    }
    private func netIncome(for month: Int) -> Double {
        return totalIncome(for: month) - totalExpense(for: month)
    }
}

struct StatisticsView: View {
    @ObservedObject var viewModel: ExpenseViewModel
    @State private var selectedMonth = Calendar.current.component(.month, from: Date())
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        VStack {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(1 ..< 13, id: \.self) { month in
                    Text("\(month)月")
                        .frame(width: 50, height: 50)
                        .background(selectedMonth == month ? Color.blue : Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                        .onTapGesture {
                            selectedMonth = month
                        }
                }
            }
            .padding()
            
            MonthlyChartView(viewModel: viewModel, selectedMonth: selectedMonth)
        }
        .navigationTitle("數據統計分析")
        .navigationBarTitleDisplayMode(.inline)
    }
}
struct MonthlyChartView: View {
    @ObservedObject var viewModel: ExpenseViewModel
    var selectedMonth: Int
    
    var body: some View {
        VStack {
            Text("收入和支出")
                .font(.title2)
                .padding()
            
            if #available(iOS 16.0, *) {
                Chart {
                    ForEach(viewModel.filterIncomeRecords(byMonth: selectedMonth)) { record in
                        BarMark(
                            x: .value("Type", record.type),
                            y: .value("Amount", record.amount)
                        )
                        .foregroundStyle(.green)
                    }
                    
                    ForEach(viewModel.filterExpenseRecords(byMonth: selectedMonth)) { record in
                        BarMark(
                            x: .value("Type", record.type),
                            y: .value("Amount", record.amount)
                        )
                        .foregroundStyle(.red)
                    }
                }
                .chartYAxisLabel("Amount")
                .chartXAxisLabel("Type")
                .padding()
            } else {
                Text("iOS 16.0 或更高版本支持图表显示")
            }
        }
    }
}

#Preview {
    ContentView()
}
