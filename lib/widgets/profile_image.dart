import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';


import '../api/apis.dart';


class ProfileImage extends StatelessWidget {
  final double size;
  final String? url;


  const ProfileImage({super.key, required this.size, this.url});


  @override
  Widget build(BuildContext context) {
    final imageUrl = url ?? (APIs.user?.photoURL ?? '');


    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            Colors.blueAccent.withOpacity(0.6),
            Colors.purpleAccent.withOpacity(0.8),
            Colors.cyanAccent.withOpacity(0.6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.35),
            blurRadius: 12,
            spreadRadius: 2,
            offset: const Offset(0, 3),
          ),
          BoxShadow(
            color: Colors.purpleAccent.withOpacity(0.25),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(2, 5),
          ),
        ],
      ),
      child: ClipOval(
        child: Container(
          margin: const EdgeInsets.all(3), // Inner padding for the gradient border effect
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.9),
          ),
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            width: size,
            height: size,
            placeholder: (context, url) => Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
              highlightColor: Colors.white,
              child: Container(
                width: size,
                height: size,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey,
                ),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              width: size,
              height: size,
              color: Colors.grey.shade200,
              child: Icon(
                CupertinoIcons.person_crop_circle_fill,
                size: size * 0.75,
                color: Colors.grey.shade700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}




