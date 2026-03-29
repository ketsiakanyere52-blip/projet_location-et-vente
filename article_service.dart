import 'dart:io';

import 'Database.dart';
import 'service_categories.dart';

class articles {
  int id;
  String nom;
  categories categorie;
  int stock;
  double prixJours;
  double prixVente;
  String barcode;
  DateTime createdAt;

  articles({
    required this.id,
    required this.nom,
    required this.stock,
    required this.prixJours,
    required this.prixVente,
    required this.categorie,
    required this.barcode,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'stock': stock,
      'prixJours': prixJours,
      'prixVente': prixVente,
      'categorie': categorie.toJson(),
      'barcode': barcode,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static Future<List<articles>> lireArticles() async {
    try {
      final conn = await Database.connect();
      final result = await conn.query('''
      SELECT a.id, a.nom, a.stock, a.prix_jour, a.prix_vente,
             a.barcode, a.created_at,
             c.id AS categorie_id, 
             c.nom AS categorie_nom
      FROM articles a
      LEFT JOIN categorie c ON a.categorie_id = c.id
    ''');
      List<articles> article = [];

      for (var row in result) {
        article.add(
          articles(
            id: row['id'],
            nom: row['nom'],
            stock: row['stock'] ?? 0,
            prixJours: (row['prix_jour'] == null)
                ? 0.0
                : (row['prix_jour'] as num).toDouble(),

            prixVente: (row['prix_vente'] == null)
                ? 0.0
                : (row['prix_vente'] as num).toDouble(),
            categorie: categories(
              id: row['categorie_id'] ?? 0,
              nom: row['categorie_nom'] ?? '',
              description: row['description'] ?? '',
            ),
            barcode: row['barcode'] ?? '',
            createdAt: row['created_at'] ?? DateTime.now(),
          ),
        );
      }
      await conn.close();
      return article;
    } catch (e) {
      print('erreurs lors de la recuperation des articles $e');
    }
    return [];
  }

  static Future<void> addArticles(
    String nom,
    int stock,
    double prix_jours,
    double prix_vente,
    categories categorie,
    String? barcode,
  ) async {
    final conn = await Database.connect();
    final finalbarcode =
        barcode ?? "ART-${DateTime.now().microsecondsSinceEpoch}";
    // si il existe
    final chek = await conn.query("SELECT id FROM articles WHERE barcode=?", [
      finalbarcode,
    ]);

    if (chek.isNotEmpty) {
      await conn.close();

      throw Exception('barcode deja utiliser');
    }

    await conn.query(
      'INSERT INTO articles(nom,stock,prix_jour,prix_vente,categorie_id, barcode)VALUES(?,?,?,?,?,?)',
      [nom, stock, prix_jours, prix_vente, categorie.id, finalbarcode],
    );
    await conn.close();
  }

  static Future<void> updateArticles(
    int id,
    String nom,
    int stock,
    double prix_jours,
    double prix_vente,
    categories categorie,
    String barcode,
  ) async {
    final conn = await Database.connect();

    await conn.query(
      "UPDATE articles SET nom=?,stock=?,prix_jour=?,prix_vente=?,categorie_id=?, barcode=? WHERE id=?",
      [nom, stock, prix_jours, prix_vente, categorie.id, barcode, id],
    );
    await conn.close();
  }

  static Future<void> deleteArticle(int id) async {
    final conn = await Database.connect();

    await conn.query('DELETE FROM articles WHERE id=?', [id]);

    await conn.close();
  }
}
