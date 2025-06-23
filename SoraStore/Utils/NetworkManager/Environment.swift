//
//  Environment.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/06/25.
//

enum AppEnvironment {
    static var baseURL: String {
        #if DEVELOPMENT
        return "https://king-prawn-app-3kxio.ondigitalocean.app/api/"
        #elseif PRODUCTION
        return "https://king-prawn-app-3kxio.ondigitalocean.app/api/"
        #else
        return "https://king-prawn-app-3kxio.ondigitalocean.app/api/"
        #endif
    }
}
