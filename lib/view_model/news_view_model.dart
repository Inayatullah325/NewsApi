
import '../model/categories_new_model.dart';
import '../model/news_headline_model.dart';
import '../respository/news_repository.dart';

class  NewsViewModel{
  final _rep= NewsRepository();
  Future<NewschennelsHeadinesModel> fetchNewsChennelHeadlinesApi()async{
    final response = await _rep.fetchNewsChennelHeadlinesApi();
    return response;
  }
  Future<CategoriesNewsmodel> fetchCategoriesNewsApi(String category)async{
    final response = await _rep.fetchCategoriesNewsModel(category);
    return response;
  }
}