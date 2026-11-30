//
//  Delete.swift
//  SQLiteWrapper
//
//  Created by OneClickDB on 31/12/2022.
//

import Foundation

extension DataManager
{
    //Delete a table entirely
    func dropTable(named tableName: String)
    {
        let query = "DROP TABLE IF EXISTS " + tableName
        
        if let statement = prepare(query)
        {
            runQuery(statement)
            
            close(statement)
        }
    }
    
    func deleteRecord(id: Int, in table: String)
    {
        let query = "DELETE FROM \(table) WHERE id = \(id)"
        
        if let statement = prepare(query)
        {
            runQuery(statement)
            
            print("Deleted row \(id) from \(table)")

            close(statement)
        }
    }
    
    func deleteRecords(ids: [Int], in table: String)
    {
        let query = "DELETE FROM \(table) WHERE id IN (\(ids.searchInteger))"
        
        if let statement = prepare(query)
        {
            runQuery(statement)
            
            print("Deleted rows \(ids.singleInteger) from \(table)")
            
            close(statement)
        }
    }
    
    //Delete all the records in a table
    func truncateTable(_ tableName: String)
    {
        let query = "DELETE FROM \(tableName)"
        
        if let statement = prepare(query)
        {
            runQuery(statement)
            
            print("Deleted all data in the table \(tableName)")

            close(statement)
        }
    }
}
