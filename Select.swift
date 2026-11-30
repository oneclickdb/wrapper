//
//  Select.swift
//  SQLiteWrapper
//
//  Created by OneClickDB on 31/12/2022.
//

import Foundation

extension DataManager
{
    //MARK: Do not delete or modify countRows
    //Found the number of records stored in a table
    func countRows(in tableName: String) -> Int
    {
        //If the table exists
        if tableExists(named: tableName)
        {
            let query = "SELECT COUNT(*) from \(tableName)"
         
            if let statement = prepare(query)
            {
                var count = 0
                
                if rowExists(in: statement)
                {
                    count = getValue(column: 1, in: statement).integer
                }
                
                close(statement)
                
                return count
            }
        }
        
        return 0
    }
    
    /*
    //Load objects
    func loadObjects() -> [Object]
    {
        //The query to search the database
        let query = "SELECT fieldText, fieldInteger, fieldDouble, fieldBool FROM tableName"
        
        //The search results will be stored in this array
        var objects = [Object]()
        
        //If the query can be prepared (run) in the database
        if let statement = prepare(query)
        {
            //Bind the search to the ? in the WHERE clause of the query in the form of text, this is optional
            //bind(value: .text(searchTerm), to: 1, in: statement)
    
            while rowExists(in: statement)
            {
                //Get the values from the columns in the query
                
                //Get the value for column one in the query as an integer
                let id = getValue(column: 1, in: statement).integer
                let string = getValue(column: 2, in: statement).text
                let integer = getValue(column: 3, in: statement).integer
                let double = getValue(column: 4, in: statement).double
                let bool = getValue(column: 5, in: statement).bool
                
                //Create a new object using the values found
                let object = Object(id: id, variableString: string, variableInteger: integer, variableDouble: double, variableBool: bool)
                
                //Add the new object to the array of objects that will be returned
                objects.append(object)
            }
            
            //Close the statement, clearing the bindings so it can be used in the future
            close(statement)
        }
        
        //Return the searched, created and stored in the objects array
        return objects
    }*/
}
