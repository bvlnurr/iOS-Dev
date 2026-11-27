//
//  HeroService.swift
//  Superheroes
//
//  Created by Балнур on 25.11.2026.
//

import Foundation

final class HeroService {

    func fetchHeroes(
        completion: @escaping (Result<[Hero], Error>) -> Void
    ) {
        let urlString = "https://cdn.jsdelivr.net/gh/akabab/superhero-api@0.3.0/api/all.json"

        guard let url = URL(string: urlString) else {
            completion(.failure(URLError(.badURL)))
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in

            if let error = error {
                completion(.failure(error))
                return
            }

            guard let http = response as? HTTPURLResponse,
                  (200...299).contains(http.statusCode),
                  let data = data else {
                completion(.failure(URLError(.badServerResponse)))
                return
            }

            do {
                let heroes = try JSONDecoder().decode(
                    [Hero].self,
                    from: data
                )

                completion(.success(heroes))
            } catch {
                completion(.failure(error))
            }

        }.resume()
    }
}

