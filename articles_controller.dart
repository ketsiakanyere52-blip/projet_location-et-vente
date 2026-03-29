import 'Database.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'service_article.dart';
import 'dart:convert';
import 'service_categories.dart';

class ControllerArticles {
  Future<Response> LireArticle(Request request) async {
    try {
      var article = await articles.lireArticles();
      return Response.ok(
        jsonEncode(article.map((c) => c.toJson()).toList()),
        headers: {'Content-type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(body: 'erreur de la recuperation');
    }
  }

  Future<Response> ajoutArticles(Request request) async {
    try {
      var body = await request.readAsString();
      var data = jsonDecode(body);
      print(data);
      int categorieId =
          data['categorie_id'] ?? 0; // récupère l’ID depuis le JSON
      categories cat = categories(id: categorieId, nom: '', description: '');
      double prixJour = (data['prix_jour'] is int)
          ? (data['prix_jour'] as int).toDouble()
          : (data['prix_jour'] ?? 0).toDouble();

      double prixVente = (data['prix_vente'] is int)
          ? (data['prix_vente'] as num)?.toDouble() ?? 0.0
          : (data['prix_vente'] ?? 0).toDouble();
      await articles.addArticles(
        data['nom'],
        data['stock'],
        prixJour,
        prixVente,
        cat,
        data['barcode'],
      );
      print('prix_jour=$prixJour, prix_vente=$prixVente');
      return Response.ok(jsonEncode("ajout reussie"));
    } catch (e) {
      return Response.internalServerError(body: "erreur d'ajout $e");
    }
  }

  Future<Response> updateArticle(Request request, String id) async {
    try {
      var body = await request.readAsString();
      var data = jsonDecode(body);
      double prixJour = (data['prix_jour'] is int)
          ? (data['prix_jour'] as int).toDouble()
          : (data['prix_jour'] ?? 0).toDouble();

      double prixVente = (data['prix_vente'] is int)
          ? (data['prix_vente'] as int).toDouble()
          : (data['prix_vente'] ?? 0).toDouble();
      int categorieId =
          data['categorie_id'] ?? 0; // récupère l’ID depuis le JSON
      categories cat = categories(id: categorieId, nom: '', description: '');
      await articles.updateArticles(
        int.parse(id),
        data['nom'],
        data['stock'],
        prixJour,
        prixVente,
        cat,
        data['barcode'] ?? '',
      );
      return Response.ok(jsonEncode("modification reussie"));
    } catch (e) {
      return Response.internalServerError(body: "erreur de modification $e");
    }
  }

  Future<Response> deleteArticles(Request request, String id) async {
    try {
      await articles.deleteArticle(int.parse(id));
      return Response.ok(jsonEncode("suppression reussie"));
    } catch (e) {
      return Response.internalServerError(body: "echec de suppression $e");
    }
  }
}
