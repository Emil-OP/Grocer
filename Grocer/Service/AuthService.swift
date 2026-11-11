//
//  AuthService.swift
//  Grocer
//
//  Created by Emil on 7/20/26.
//

import Foundation

protocol AuthServiceProtocol {
    func login(username: String, password: String) async throws -> LoginResponse
    func register(username: String, password: String, name: String) async throws
        -> RegistrationResponse
    func refresh(refreshToken: String) async throws -> RefreshResponse
}

class AuthService: AuthServiceProtocol {

    let baseURL =
        Bundle.main.object(forInfoDictionaryKey: "BASE_URL") as? String
    let apiClient: any APIClientProtocol

    init(apiClient: any APIClientProtocol) {
        self.apiClient = apiClient
    }

    func login(username: String, password: String) async throws -> LoginResponse
    {
        let loginPayload = LoginPayload(username: username, password: password)

        return try await apiClient.send(
            Endpoint(
                path: "/login",
                method: .post,
                body: loginPayload,
                requireAuth: false
            )
        )
    }

    func register(username: String, password: String, name: String) async throws
        -> RegistrationResponse
    {
        let registrationPayload = RegistrationPayload(
            username: username,
            password: password,
            name: name
        )

        return try await apiClient.send(
            Endpoint(
                path: "/register",
                method: .post,
                body: registrationPayload,
                requireAuth: false
            )
        )
    }

    func refresh(refreshToken: String) async throws -> RefreshResponse {
        let refreshPayload = RefreshPayload(refreshToken: refreshToken)

        return try await apiClient.send(
            Endpoint(path: "/refresh",
                     method: .post,
                     body: refreshPayload
            )
        )
    }
}

// DTOs

//MARK: Login

struct LoginPayload: Encodable {
    let username: String
    let password: String
}

struct LoginResponse: Decodable {
    let accessToken: String
    let refreshToken: String

    private enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
    }
}

//MARK: Registration

struct RegistrationPayload: Encodable {
    let username: String
    let password: String
    let name: String
}

struct RegistrationResponse: Decodable {
    let accessToken: String
    let refreshToken: String
    let username: String
    let name: String

    private enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case username
        case name
    }
}

//MARK: REFRESH

struct RefreshPayload: Encodable {
    let refreshToken: String
}
struct RefreshResponse: Decodable {
    let accessToken: String

    private enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
    }
}
