//
//  Hero.swift
//  Superheroes
//
//  Created by Балнур on 25.11.2026.
//

import Foundation

struct Hero: Codable {
    let id: Int
    let name: String
    let powerstats: Powerstats?
    let appearance: Appearance?
    let biography: Biography?
    let images: HeroImages?
}

struct Powerstats: Codable {
    let intelligence: Int?
    let strength: Int?
    let speed: Int?
    let durability: Int?
    let power: Int?
    let combat: Int?
}

struct Appearance: Codable {
    let gender: String?
    let race: String?
    let height: [String]?
    let weight: [String]?
}

struct Biography: Codable {
    let fullName: String?
    let publisher: String?
    let alignment: String?
}

struct HeroImages: Codable {
    let md: String?
    let lg: String?
}


