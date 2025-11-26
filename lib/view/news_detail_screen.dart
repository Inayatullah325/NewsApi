import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class NewsDetailScreen extends StatefulWidget {
  String newImage, newsTitle, newsDate, author,description, content, source;
   NewsDetailScreen({super.key,
    required this.newImage,
    required this.newsTitle,
    required this.newsDate,
    required this.author,
    required this.description,
    required this.content,
    required this.source,
  });

  @override
  State<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  final format=DateFormat("MMMM dd, yyyy");
  @override
  Widget build(BuildContext context) {
    final width= MediaQuery.sizeOf(context).width * 1;
    final height= MediaQuery.sizeOf(context).height * 1;
    DateTime dateTime= DateTime.parse(widget.newsDate);
    return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      body: Stack(
        children: [
          Container(
            height: height*.45,
            child: ClipRRect(
              borderRadius:const BorderRadius.only(
                topLeft: Radius.circular(30),
                bottomRight: Radius.circular(40),
              ),
              child: CachedNetworkImage(
                  imageUrl: widget.newImage,
                fit: BoxFit.cover,
                placeholder: (context, ulr)=> Center(child: CircularProgressIndicator()),
              ),
            ),
          ),
          Container(
            height: height*.6,
            margin: EdgeInsets.only(top: height* .4),
            padding: EdgeInsets.only(top: 20, right: 20, left: 20 ),
            decoration: BoxDecoration(
              color: Colors.white,
                borderRadius:const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  bottomRight: Radius.circular(40),
                )
            ),
            child: ListView(
              children: [
                Text(widget.newsTitle, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 20,color: Colors.black54),),
                SizedBox(height: height*.02,),
                Row(
                  children: [
                    Text(widget.source, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12,color: Colors.black54),),
                    Text(format.format(dateTime), style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 12,color: Colors.black54),)

                  ],
                ),
                SizedBox(height: height* .03,),
                Text(widget.description, style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 12,color: Colors.black54),),
              ],
            ),
          )
        ],
      ),
    );
  }
}
