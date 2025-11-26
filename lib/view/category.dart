import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';


import '../model/categories_new_model.dart';
import '../view_model/news_view_model.dart';
import 'home_screen.dart';

class Category extends StatefulWidget {
  const Category({super.key});

  @override
  State<Category> createState() => _CategoryState();

}

class _CategoryState extends State<Category> {
  NewsViewModel newsViewModel = NewsViewModel();


  final format=DateFormat("MMMM dd, yyyy");
  String categoryname= 'general';
  List<String> CategoriesList =[
    'General',
    'Entertainment',
    'Health',
    'Business',
    'Technology'
  ];

  @override
  Widget build(BuildContext context) {
    final width= MediaQuery.sizeOf(context).width * 1;
    final height= MediaQuery.sizeOf(context).height * 1;
    return Scaffold(
       appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          children: [
            SizedBox(
          height: 50,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: CategoriesList.length,
            itemBuilder: (context, index){
              return InkWell(
                onTap: (){
                  categoryname= CategoriesList[index];
                  setState(() {

                  });
                },
                child: Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: categoryname ==CategoriesList[index]? Colors.blue : Colors.grey,
                      borderRadius: BorderRadius.circular(20)
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Center(child: Text(CategoriesList[index].toString(), style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: Colors.white
                      ),)),
                    ),
                  ),
                ),
              );
            }

        ),
            ),
            SizedBox(height: 20,),
            Expanded(
              child: FutureBuilder<CategoriesNewsmodel>(
                  future: newsViewModel.fetchCategoriesNewsApi(categoryname),
                  builder: (BuildContext context, snapshot){
                    if(snapshot.connectionState== ConnectionState.waiting){
                      return Center(
                        child: SpinKitCircle(
                          size: 50,
                          color: Colors.amber,
                        ),
                      );
                    }else{
                      return ListView.builder(
                          itemCount: snapshot.data!.articles!.length,
                          scrollDirection: Axis.vertical,
                          itemBuilder: (context, index){
                            DateTime dateTime= DateTime.parse(snapshot.data!.articles![index].publishedAt.toString());
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 15.0),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(15),
                                    child: CachedNetworkImage(
                                      imageUrl: snapshot.data!.articles![index].urlToImage.toString(),
                                      fit: BoxFit.cover,
                                      height: height* .18,
                                      width: width* .3,
                                      placeholder: (context, url)=> Container(
                                        child: Center(
                                          child: SpinKitCircle(
                                            size: 50,
                                            color: Colors.amber,
                                          ),
                                        ),
                                      ),
                                      errorWidget: (context, url, error)=>Icon(Icons.error_outline, color: Colors.red,),
                                    ),
                                  ),
                                  Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Container(
                                          height: height*.18,
                                          padding: EdgeInsets.only(left: 15),
                                          child: Column(
                                          children: [
                                            Text(snapshot.data!.articles![index].title.toString(),
                                              maxLines: 3,
                                              style: GoogleFonts.poppins(
                                                fontSize: 15,
                                                color: Colors.black54, fontWeight: FontWeight.w700
                                              ),
                                            ),
                                            Spacer(),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(snapshot.data!.articles![index].source!.name.toString(),

                                                  style: GoogleFonts.poppins(
                                                      fontSize: 10,
                                                      color: Colors.black54, fontWeight: FontWeight.w700
                                                  ),
                                                ),
                                                Text(
                                                  format.format(dateTime),
                                                  style: GoogleFonts.poppins(
                                                      fontSize: 10,
                                                      color: Colors.black54, fontWeight: FontWeight.w500
                                                  ),
                                                ),
                                              ],
                                            )
                                          ],
                                          ),
                                        ),
                                      )
                                  )
                                ],
                              ),
                            );
                          }
                      );
                    }
                  }
              ),
            ),
        ],
            ),
      ),
    );
  }
}
