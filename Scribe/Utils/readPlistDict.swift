//
//  readPlist.swift
//  Scribe
//
//  Created by Tiago Prestes on 19/03/26.
//

import Foundation

func readPlistDict(for fileName: String, in keyName: String) -> String? {
    if let path = Bundle.main.path(forResource: fileName, ofType: "plist"),
       let dict = NSDictionary(contentsOfFile: path) as? [String: AnyObject],
       let value = dict[keyName] as? String {
        return value
    }
    return nil
}
