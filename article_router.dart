import 'package:mysql1/mysql1.dart';
import 'package:shelf_router/shelf_router.dart';
import 'controller_articles.dart';

class Articlerouter {
  Router get router {
    final router = Router();
    final articlecontroller = ControllerArticles();

    router.get('/article', articlecontroller.LireArticle);
    router.post('/article', articlecontroller.ajoutArticles);
    router.put('/article/<id>', articlecontroller.updateArticle);
    router.delete('/article/<id>', articlecontroller.deleteArticles);

    return router;
  }
}
