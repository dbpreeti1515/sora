//
//  Environment.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/06/25.
//

enum AppEnvironment {
    static var baseURL: String {
        #if DEVELOPMENT
        return "https://king-prawn-app-3kxio.ondigitalocean.app"
        #elseif PRODUCTION
        return "https://api.sorastore.shop"
        #else
        return "https://king-prawn-app-3kxio.ondigitalocean.app"
        #endif
    }
    
    static var current: String {
         #if DEVELOPMENT
         return "Development"
         #elseif PRODUCTION
         return "Production"
         #else
         return "Unknown"
         #endif
     }
}
