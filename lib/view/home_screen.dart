// Your imports remain unchanged
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../model/categories_new_model.dart';
import '../model/news_headline_model.dart';
import '../view_model/news_view_model.dart';
import 'category.dart';
import 'news_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

enum FilterList { bbcNews, aryNews, independent, reuters, cnn, alJazeera }

class _HomeScreenState extends State<HomeScreen> {
  NewsViewModel newsViewModel = NewsViewModel();
  FilterList? selectedMenu;
  final format = DateFormat("MMMM dd, yyyy");
  String name = 'bbc-news';

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width * 1;
    final height = MediaQuery.sizeOf(context).height * 1;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => Category()),
            );
          },
          icon: Image.asset(
            "images/category_icon.png",
            height: 30,
            width: 30,
          ),
        ),
        title: Text(
          "News",
          style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<FilterList>(
            initialValue: selectedMenu,
            icon: Icon(Icons.more_vert),
            onSelected: (FilterList item) {
              switch (item) {
                case FilterList.bbcNews:
                  name = 'bbc-news';
                  break;
                case FilterList.aryNews:
                  name = 'ary-news';
                  break;
                case FilterList.alJazeera:
                  name = 'al-jazeera-english';
                  break;
                case FilterList.cnn:
                  name = 'cnn';
                  break;
                default:
                  break;
              }
              setState(() {
                selectedMenu = item;
              });
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<FilterList>>[
              PopupMenuItem(value: FilterList.bbcNews, child: Text("BBC News")),
              PopupMenuItem(value: FilterList.aryNews, child: Text("ARY News")),
              PopupMenuItem(value: FilterList.alJazeera, child: Text("ALJAZEERA News")),
              PopupMenuItem(value: FilterList.cnn, child: Text("CNN News")),
            ],
          )
        ],
      ),
      body: ListView(
        children: [
          SizedBox(
            height: height * .5,
            width: width,
            child: FutureBuilder<NewschennelsHeadinesModel>(
              future: newsViewModel.fetchNewsChennelHeadlinesApi(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: spinkit2);
                } else if (snapshot.hasError || !snapshot.hasData || snapshot.data!.articles == null) {
                  return Center(child: Text("No news found."));
                } else {
                  return ListView.builder(
                    itemCount: snapshot.data!.articles!.length,
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      final article = snapshot.data!.articles![index];
                      final dateTime = DateTime.parse(article.publishedAt ?? DateTime.now().toString());
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => NewsDetailScreen(
                                newImage: article.urlToImage ?? "",
                                newsTitle: article.title ?? "",
                                newsDate: article.publishedAt ?? "",
                                author: article.author ?? "Unknown",
                                description: article.description ?? "",
                                content: article.content ?? "",
                                source: article.source?.name ?? "Unknown",
                              ),
                            ),
                          );
                        },
                        child: SizedBox(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                height: height * .6,
                                width: width * .9,
                                padding: EdgeInsets.symmetric(horizontal: height * .02),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: CachedNetworkImage(
                                    imageUrl: article.urlToImage ?? "",
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => spinkit2,
                                    errorWidget: (context, url, error) => Icon(Icons.error_outline, color: Colors.red),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 20,
                                child: Card(
                                  elevation: 5,
                                  color: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  child: Container(
                                    alignment: Alignment.center,
                                    padding: EdgeInsets.all(15),
                                    height: height * .22,
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: width * .7,
                                          child: Text(
                                            article.title ?? "",
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                        Spacer(),
                                        Container(
                                          width: width * .7,
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                article.source?.name ?? "",
                                                style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                                              ),
                                              Text(
                                                format.format(dateTime),
                                                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
                                              ),
                                            ],
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ),

          /// CATEGORY SECTION
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: FutureBuilder<CategoriesNewsmodel>(
              future: newsViewModel.fetchCategoriesNewsApi('General'),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: spinkit2);
                } else if (snapshot.hasError || !snapshot.hasData || snapshot.data!.articles == null) {
                  return Center(child: Text("No category news found."));
                } else {
                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: snapshot.data!.articles!.length,
                    physics: NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      final article = snapshot.data!.articles![index];
                      final dateTime = DateTime.parse(article.publishedAt ?? DateTime.now().toString());
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 15.0),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: CachedNetworkImage(
                                imageUrl: article.urlToImage ?? "",
                                fit: BoxFit.cover,
                                height: height * .18,
                                width: width * .3,
                                placeholder: (context, url) => spinkit2,
                                errorWidget: (context, url, error) =>
                                    Icon(Icons.error_outline, color: Colors.red),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Container(
                                  height: height * .18,
                                  padding: EdgeInsets.only(left: 15),
                                  child: Column(
                                    children: [
                                      Text(
                                        article.title ?? "",
                                        maxLines: 3,
                                        style: GoogleFonts.poppins(
                                          fontSize: 15,
                                          color: Colors.black54,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Spacer(),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            article.source?.name ?? "",
                                            style: GoogleFonts.poppins(
                                              fontSize: 10,
                                              color: Colors.black54,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            format.format(dateTime),
                                            style: GoogleFonts.poppins(
                                              fontSize: 10,
                                              color: Colors.black54,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

const spinkit2 = SpinKitFadingCircle(
  color: Colors.amber,
  size: 50,
);

















// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_spinkit/flutter_spinkit.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:newsapi/model/news_headline_model.dart';
// import 'package:newsapi/view_model/news_view_model.dart';
//
// import '../model/categories_new_model.dart';
// import 'category.dart';
// import 'news_detail_screen.dart';
//
// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});
//
//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }
// enum FilterList {bbcNews, aryNews, independent, reuters, cnn, alJazeera}
// class _HomeScreenState extends State<HomeScreen> {
//   NewsViewModel newsViewModel = NewsViewModel();
//   FilterList? selectedMenu;
//   final format=DateFormat("MMMM dd, yyyy");
//   String name= 'bbc-news';
//   @override
//   Widget build(BuildContext context) {
//     final width= MediaQuery.sizeOf(context).width * 1;
//     final height= MediaQuery.sizeOf(context).height * 1;
//     return Scaffold(
//        appBar: AppBar(
//          leading: IconButton(onPressed: (){
//            Navigator.push(context, MaterialPageRoute(builder: (context)=>Category()));
//          },
//              icon: Image.asset("images/category_icon.png",
//                height: 30,
//                width: 30,
//              ),
//          ),
//          title: Text("News", style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700),),
//          centerTitle: true,
//          actions: [
//            PopupMenuButton<FilterList>(
//              initialValue: selectedMenu,
//                icon: Icon(Icons.more_vert,),
//                onSelected: (FilterList item){
//                 if(FilterList.bbcNews.name==item.name){
//                   name = 'bbc-news';
//                 }
//                 if(FilterList.aryNews.name==item.name){
//                   name = 'ary-news';
//                 }
//
//                 if(FilterList.alJazeera.name==item.name){
//                   name = 'al-jazeera-english';
//                 }
//                 if(FilterList.cnn.name==item.name){
//                   name = 'cnn';
//                 }
//                 setState(() {
//                   selectedMenu = item;
//                 });
//                },
//                itemBuilder: (BuildContext context)=> <PopupMenuEntry<FilterList>>[
//                  PopupMenuItem<FilterList>(
//                    value: FilterList.bbcNews,
//                      child: Text("BBC News")
//                  ),
//                  PopupMenuItem<FilterList>(
//                      value: FilterList.aryNews,
//                      child: Text("ARY News")
//                  ),
//                  PopupMenuItem<FilterList>(
//                      value: FilterList.alJazeera,
//                      child: Text("ALJAZEERA News")
//                  ),
//                  PopupMenuItem<FilterList>(
//                      value: FilterList.cnn,
//                      child: Text("CNN News")
//                  )
//                ]
//            )
//          ],
//        ),
//       body: ListView(
//         children: [
//           SizedBox(
//             height: height* .5,
//             width: width,
//             child: FutureBuilder<NewschennelsHeadinesModel>(
//                 future: newsViewModel.fetchNewsChennelHeadlinesApi(),
//                 builder: (BuildContext context, snapshot){
//                   if(snapshot.connectionState== ConnectionState.waiting){
//                     return Center(
//                       child: SpinKitCircle(
//                         size: 50,
//                         color: Colors.amber,
//                       ),
//                     );
//                   }else{
//                     return ListView.builder(
//                       itemCount: snapshot.data!.articles!.length,
//                         scrollDirection: Axis.horizontal,
//                         itemBuilder: (context, index){
//                         DateTime dateTime= DateTime.parse(snapshot.data!.articles![index].publishedAt.toString());
//                           return InkWell(
//                             onTap: () {
//                               Navigator.push(context, MaterialPageRoute(builder: (context)=>
//                               NewsDetailScreen(
//                                 newImage:  snapshot.data!.articles![index].urlToImage.toString(),
//                                 newsTitle: snapshot.data!.articles![index].title.toString(),
//                                 newsDate: snapshot.data!.articles![index].publishedAt.toString(),
//                                 author: snapshot.data!.articles![index].author.toString(),
//                                 description: snapshot.data!.articles![index].description.toString(),
//                                 content:snapshot.data!.articles![index].content.toString(),
//                                 source: snapshot.data!.articles![index].source!.name.toString(),
//
//                               )
//                               ));
//                             },
//                             child: SizedBox(
//                               child: Stack(
//                                 alignment: Alignment.center,
//                                 children: [
//                                 Container(
//                                  height: height* .6,
//                                   width: width*.9,
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: height* .02
//                                   ),
//                                   child: ClipRRect(
//                                     borderRadius: BorderRadius.circular(15),
//                                     child: CachedNetworkImage(
//                                         imageUrl: snapshot.data!.articles![index].urlToImage.toString(),
//                                       fit: BoxFit.cover,
//                                       placeholder: (context, url)=> Container(
//                                         child: spinkit2,
//                                       ),
//                                       errorWidget: (context, url, error)=>Icon(Icons.error_outline, color: Colors.red,),
//                                     ),
//                                   ),
//                                 ),
//                                   Positioned(
//                                     bottom: 20,
//                                     child: Card(
//                                       elevation: 5,
//                                       color: Colors.white,
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius: BorderRadius.circular(12),
//                                       ),
//                                       child: Container(
//                                         alignment: Alignment.center,
//                                         padding: EdgeInsets.all(15),
//                                         height: height*.22,
//                                         child: Column(
//                                           mainAxisAlignment: MainAxisAlignment.center,
//                                           crossAxisAlignment: CrossAxisAlignment.center,
//                                           children: [
//                                             Container(
//                                               width: width* .7,
//                                               child: Text(snapshot.data!.articles![index].title.toString(),
//                                                   maxLines: 2,
//                                                   overflow: TextOverflow.ellipsis,
//                                                   style:
//                                                 GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700)
//                                                 ),
//                                             ),
//                                             Spacer(),
//                                             Container(
//                                               width: width* .7,
//                                               child: Row(
//                                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                 children: [
//                                                    Text(snapshot.data!.articles![index].source!.name.toString(),
//                                                       maxLines: 2,
//                                                       overflow: TextOverflow.ellipsis,
//                                                       style:
//                                                       GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)
//                                                   ),
//                                                    Text(format.format(dateTime),
//                                                       maxLines: 2,
//                                                       overflow: TextOverflow.ellipsis,
//                                                       style:
//                                                       GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500)
//                                                   ),
//                                                 ],
//                                               ),
//                                             )
//                                           ],
//                                         ),
//                                       ),
//                                     ),
//                                   )
//                                 ],
//                               ),
//                             ),
//                           );
//                         }
//                     );
//                   }
//                 }
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: FutureBuilder<CategoriesNewsmodel>(
//                 future: newsViewModel.fetchCategoriesNewsApi('General'),
//                 builder: (BuildContext context, snapshot){
//                   if(snapshot.connectionState== ConnectionState.waiting){
//                     return Center(
//                       child: SpinKitCircle(
//                         size: 50,
//                         color: Colors.amber,
//                       ),
//                     );
//                   }else{
//                     return ListView.builder(
//                       shrinkWrap: true,
//                         itemCount: snapshot.data!.articles!.length,
//                         scrollDirection: Axis.vertical,
//                         itemBuilder: (context, index){
//                           DateTime dateTime= DateTime.parse(snapshot.data!.articles![index].publishedAt.toString());
//                           return SingleChildScrollView(
//                             child: Padding(
//                               padding: const EdgeInsets.only(bottom: 15.0),
//                               child: Row(
//                                 children: [
//                                   ClipRRect(
//                                     borderRadius: BorderRadius.circular(15),
//                                     child: CachedNetworkImage(
//                                       imageUrl: snapshot.data!.articles![index].urlToImage.toString(),
//                                       fit: BoxFit.cover,
//                                       height: height* .18,
//                                       width: width* .3,
//                                       placeholder: (context, url)=> Container(
//                                         child: Center(
//                                           child: SpinKitCircle(
//                                             size: 50,
//                                             color: Colors.amber,
//                                           ),
//                                         ),
//                                       ),
//                                       errorWidget: (context, url, error)=>Icon(Icons.error_outline, color: Colors.red,),
//                                     ),
//                                   ),
//                                   Expanded(
//                                       child: Padding(
//                                         padding: const EdgeInsets.all(8.0),
//                                         child: Container(
//                                           height: height*.18,
//                                           padding: EdgeInsets.only(left: 15),
//                                           child: Column(
//                                             children: [
//                                               Text(snapshot.data!.articles![index].title.toString(),
//                                                 maxLines: 3,
//                                                 style: GoogleFonts.poppins(
//                                                     fontSize: 15,
//                                                     color: Colors.black54, fontWeight: FontWeight.w700
//                                                 ),
//                                               ),
//                                               Spacer(),
//                                               Row(
//                                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                 children: [
//                                                   Text(snapshot.data!.articles![index].source!.name.toString(),
//
//                                                     style: GoogleFonts.poppins(
//                                                         fontSize: 10,
//                                                         color: Colors.black54, fontWeight: FontWeight.w700
//                                                     ),
//                                                   ),
//                                                   Text(
//                                                     format.format(dateTime),
//                                                     style: GoogleFonts.poppins(
//                                                         fontSize: 10,
//                                                         color: Colors.black54, fontWeight: FontWeight.w500
//                                                     ),
//                                                   ),
//                                                 ],
//                                               )
//                                             ],
//                                           ),
//                                         ),
//                                       )
//                                   )
//                                 ],
//                               ),
//                             ),
//                           );
//                         }
//                     );
//                   }
//                 }
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
// const spinkit2 = SpinKitFadingCircle(
//   color: Colors.amber,
//   size: 50,
// );
