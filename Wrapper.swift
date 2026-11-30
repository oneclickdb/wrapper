//
//  Create.swift
//  SQLiteWrapper
//
//  Created by OneClickDB on 29/12/2022.
//

import Foundation
import SQLite3

extension Database
{
    //Prepare the sql for the open database
    func prepare(_ sql: String) -> OpaquePointer?
    {
        var optionalStatement: OpaquePointer?
        
        let result = sqlite3_prepare_v2(db, sql, -1, &optionalStatement, nil)
        
        //There was a problem with the SQL or the statement does not exist (database may not be open/exists)
        guard result == SQLITE_OK, let statement = optionalStatement else
        {
            //Close the statement created in this function
            sqlite3_finalize(optionalStatement)
            print("Invalid SQL preparing query: \n\(sql)")
            return nil
        }
        
        return statement
    }
    
    func printPreparedStatement(_ statement: OpaquePointer)
    {
        if let expandedSQL = sqlite3_expanded_sql(statement)
        {
            print(String(cString: expandedSQL))
            sqlite3_free(expandedSQL)
        }
    }
    
    func executeSQL(_ sql: String)
    {
        var errMsg: UnsafeMutablePointer<Int8>? = nil
        
        if sqlite3_exec(db, sql, nil, nil, &errMsg) != SQLITE_OK
        {
            if let error = errMsg
            {
                print("Error executing SQL: \(String(cString: error))")
                sqlite3_free(error)
            }
            else
            {
                //Completed the query
            }
        }
    }
    
    //Bind a value to the ? in the query of a statement
    func bind(value: Value, to index: Int32, in statement: OpaquePointer)
    {
        let result: Int32
        
        switch value
        {
        case .double(let double):
            result = sqlite3_bind_double(statement, index, double)
        case .integer(let int):
            result = sqlite3_bind_int64(statement, index, Int64(int))
        case .bool(let bool):
            result = sqlite3_bind_int64(statement, index, bool ? 1 : 0)
        case .text(let text):
            result = sqlite3_bind_text(statement, index, text, -1, SQLITE_TRANSIENT)
        case .null:
            result = sqlite3_bind_null(statement, index)
        }
        
        if result != SQLITE_OK
        {
            print("Error binding value \(value) to index \(index)")
        }
    }
    
    //Run a query
    @discardableResult
    func runQuery(_ statement: OpaquePointer, errorMessage: String = "") -> Bool
    {
        let result = sqlite3_step(statement)
        var success = false
        
        if result == SQLITE_DONE
        {
            // Handle success
            success = true
        }
        else
        {
            if errorMessage.isEmpty
            {
                print("Query not successfully executed")
            }
            else
            {
                print(errorMessage)
            }
            
            if result == SQLITE_ERROR
            {
                print("Generic SQLITE_ERROR")
            }
            else if result == SQLITE_LOCKED
            {
                print("Database locked SQLITE_LOCKED")
            }
            
            print(String(cString: sqlite3_errmsg(db)))
            
            success = false
        }

        sqlite3_reset(statement)
        sqlite3_clear_bindings(statement)
        
        return success
    }
    
    //Check that a row has not been looped through in the results of a query
    func rowExists(in statement: OpaquePointer) -> Bool
    {
        return sqlite3_step(statement) == SQLITE_ROW
    }
    
    //To retrieve the value for a column
    func getValue(column: Int32, in statement: OpaquePointer) -> (double: Double, integer: Int, bool: Bool, text: String, isNull: Bool)
    {
        let type = sqlite3_column_type(statement, column - 1)
        
        switch type
        {
        case SQLITE_FLOAT:
            return Value.double(sqlite3_column_double(statement, column - 1)).data
        case SQLITE_INTEGER:
            return Value.integer(Int(sqlite3_column_int64(statement, column - 1))).data
        case SQLITE_TEXT:
            return Value.text(String(describing: String(cString: sqlite3_column_text(statement, column - 1)))).data
        case SQLITE_NULL:
            return (double: 0.0, integer: 0, bool: false, text: "", isNull: true)
        default:
            return Value.text("").data
        }
    }
    
    //Reset the statement so the query can have new binding values
    func reset(_ statement: OpaquePointer)
    {
        sqlite3_reset(statement)
    }
    
    //Close the prepared statement
    func close(_ statement: OpaquePointer)
    {
        sqlite3_finalize(statement)
    }
}

//Data types (values) possible in SQLite, implement using .text(yourString), .integer(yourInteger)
enum Value
{
    case double(Double)
    case integer(Int)
    case bool(Bool)
    case text(String)
    case null
    
    var data: (double: Double, integer: Int, bool: Bool, text: String, isNull: Bool) {
        switch self {
        case .double(let value):
            return (double: value, integer: Int(value), bool: value == 1, text: "\(value)", isNull: false)
        case .integer(let value):
            return (double: Double(value), integer: value, bool: value == 1, text: "\(value)", isNull: false)
        case .bool(let value):
            return (double: value ? 1 : 0, integer: value ? 1 : 0, bool: value, text: "", isNull: false)
        case .text(let value):
            return (double: 0, integer: 0, bool: value == "1", text: value, isNull: false)
        case .null:
            return (double: 0, integer: 0, bool: false, text: "", isNull: true)
        }
    }
}

func parseCSV(from api: String) async -> Data
{
    var dictionary = [[String : Any]]()
    
    guard let url = URL(string: api) else { print("Invalid url: \(api)"); return Data() }
    
    do
    {
        let (data, _) = try await URLSession.shared.data(from: url)
        
        let csv = data.print
        
        let rows = csv.rows
        
        if let headingRow = rows.first, headingRow.columns.count > 0
        {
            let headings = headingRow.columns
            
            let columnCount = headings.count

            guard rows.count > 1 else { print("CSV contains one row: \n\(api)"); return Data() }
            
            for rowIndex in 1..<rows.count
            {
                let columns = rows[rowIndex].columns
                
                if columns.count == columnCount
                {
                    var newData = [String : Any]()
                    
                    for columnIndex in 0..<columnCount
                    {
                        let heading = headings[columnIndex]
                        
                        let value = columns[columnIndex]
                        
                        newData[heading] = value
                    }
                    
                    dictionary.append(newData)
                }
            }
        }
    }
    catch
    {
        print("Can not get data as a String from the url: \(api)")
    }
    
    guard let json = try? JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted) else { return Data() }
    
    return json
}
