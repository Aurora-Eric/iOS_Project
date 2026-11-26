# iOS_Project# Simple Expense Tracker (iOS)

**極簡記帳 App**

> Final project for the iOS Development course · Department of Computer Science, University of Taipei · Solo project

## Motivation

Small, unnoticed purchases add up fast, but most budgeting apps make logging an entry slow and cluttered. I built a clean, minimal expense tracker where recording a transaction takes just a few taps.

## Features

- **Quick entry**: tap a category icon (salary, food, housing, transport, and more), then enter the date, amount and an optional note
- **History**: pick a month to see all its income and expenses in chronological order
- **Monthly summary**: total income, total expenses and net income for the selected month
- **Statistics**: a per-category bar chart for the selected month, with income in green and expenses in red
- **Local data storage** using JSON files

## Tech Stack

- Swift
- Xcode
- JSON for local persistence

## Challenges & What I Learned

- **Layout**: getting a clean, consistent UI across screens took a lot of iteration on both design and code.
- **Data persistence**: saving data reliably was the hardest part. I solved it by storing transactions in a JSON file.

---

### 中文簡介

一款介面簡潔的 iOS 記帳 App，用 Swift 開發，全部由我獨立完成。可以用分類圖示快速新增收支，依月份查看歷史紀錄、月度總結（總收入、總支出、淨收入），並用長條圖分析各分類的收支，資料以 JSON 儲存在本機。
