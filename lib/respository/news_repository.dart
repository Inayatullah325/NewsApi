import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../model/categories_new_model.dart';
import '../model/news_headline_model.dart';
class NewsRepository{

  Future<NewschennelsHeadinesModel> fetchNewsChennelHeadlinesApi()async{
    String url= "https://newsapi.org/v2/top-headlines?sources=ary-news&apiKey=bdb1bfd6d0f147d993bc286b70c581fb";
    final response= await http.get(Uri.parse(url));
    if(kDebugMode){
      print(response.body);
    }
    if(response.statusCode == 200){
      final body = jsonDecode(response.body);
      return NewschennelsHeadinesModel.fromJson(body);
    }
    throw Exception("error");

  }
  Future<CategoriesNewsmodel> fetchCategoriesNewsModel(String category)async{
    String url= "https://newsapi.org/v2/everything?q=${category}&apiKey=bdb1bfd6d0f147d993bc286b70c581fb";
    final response= await http.get(Uri.parse(url));
    if(kDebugMode){
      print(response.body);
    }
    if(response.statusCode == 200){
      final body = jsonDecode(response.body);
      return CategoriesNewsmodel.fromJson(body);
    }
    throw Exception("error");

  }
}


//https://newsapi.org/v2/everything?q=tesla&from=2025-06-22&sortBy=publishedAt&apiKey=3eda89e933e942b9ac3a3eb863cf8f49