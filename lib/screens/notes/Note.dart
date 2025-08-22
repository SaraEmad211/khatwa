
// ignore_for_file: file_names, depend_on_referenced_packages, non_constant_identifier_names, avoid_print, use_build_context_synchronously, deprecated_member_use

import 'dart:io';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;
       import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_quill_extensions/flutter_quill_extensions.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'dart:convert';

import 'package:session3/package/drawer.dart';

class Note extends StatefulWidget {
    final String ?Noteid;
  final String Folderid;

  const Note({super.key,  this. Noteid,required  this.Folderid});

  @override
  State<Note> createState() => _NoteState();
}

class _NoteState extends State<Note> {
  final TextEditingController titleController = TextEditingController();
       final TextEditingController descriptionController = TextEditingController();
               quill.QuillController _controller = quill.QuillController.basic();
final FocusNode _editorFocusNode = FocusNode();
final List<Color> noteColors = [
  // Colors.white,
  // Color(0xfffef3c7), // light yellow
  // Color(0xffd1fae5), // mint
  // Color(0xffe0f2fe), // baby blue
  // Color(0xffede9fe), // lavender
  // Color(0xfffce7f3), // pink
  // Color(0xfffff1f2), // rose
  // Color(0xfffff7ed), // peach
  // Color(0xfff0fdf4), // light green
  // Color(0xFFFAF0E6), 
  // Color(0xFFE0BBE4),
  // Color(0xFF957DAD),
  // Color(0xFFD291BC),
  // Color(0xFFFEC8D8),
  // Color(0xFFFFDFD3),
  // Color(0xFFFEEBCB),
 Color(0xFFFFFBF0), 
  Color(0xFFF5F0E1), 
  Color(0xFFF8F8F8), 
  Color(0xFFFFF3E0),
  Color(0xFFF3E5F5), 
  Color(0xffE9E6FB), 


  Color(0xFF2E2E38), 

];
final List<Color> darkNoteColors = [
  // Color(0xFF2E3440), 
  // Color(0xFF3B4252), 
  // Color(0xFF4C566A),
  // Color(0xFF5E548E), 
  // Color(0xFF6A4C93), 
  // Color(0xFF2A2D34), 
  // Color(0xFF1B1B2F), 
  // Color(0xFF222831), 
  // Color(0xFF2C2C54),
  // Color(0xFF3D3B40), 
];

File? imageFile;
Future<void> pickImage(ImageSource source) async {
  final ImagePicker picker = ImagePicker();
  final XFile? photo = await picker.pickImage(
    source: source,
    maxWidth: 100.w,
    maxHeight:  200.h,
    imageQuality: 50,
  );

  print("📷 Picked photo: $photo");

  if (photo != null) {
    imageFile = File(photo.path);

    try {
      final imageUrl = await uploadImageToCloudinary(imageFile!);

      if (imageUrl != null) {
        final index = _controller.selection.baseOffset;
        final length = _controller.selection.extentOffset - index;

        if (index >= 0 && index <= _controller.document.length) {
          _controller.document
            ..replace(index, length, quill.BlockEmbed.image(imageUrl))
            ..insert(index + 1, '\n');
        }

        setState(() {});
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Image upload failed")),
        );
      }
    } catch (e, st) {
      print("🔥 Exception during upload: $e");
      print("📌 Stack trace:\n$st");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred while uploading the image")),
      );
    }
  } else {
    print("❌ No photo was picked");
  }
}


@override
void initState() {
    super.initState();
if(widget.Noteid!=null){
getNotes();


}

  _controller.addListener(() {
    setState(() {}); 
  });
         }

getNotes() async {
  final userId = FirebaseAuth.instance.currentUser!.uid; 

  final result = await FirebaseFirestore.instance
      .collection("users")
      .doc(userId)
      .collection("categories")
      .doc(widget.Folderid)
      .collection("notes")
      .doc(widget.Noteid)
      .get();

  titleController.text = result["title"];

  if (result.data()!.containsKey("color")) {
    selectedColor = Color(result["color"]);
  }

  final contentJson = result["content"];
  try {
    final doc = quill.Document.fromJson(contentJson);
    _controller = quill.QuillController(
      document: doc,
      selection: TextSelection.collapsed(offset: 0),
    );
  } catch (e) {
    final doc = quill.Document()..insert(0, result["content"]);
    _controller = quill.QuillController(
      document: doc,
      selection: TextSelection.collapsed(offset: 0),
    );
  }

  setState(() {});
}

add_Note() async {
  if( titleController.text==''&&_controller.document.isEmpty()){
  Navigator.of(context).pop();
  return;}
  final noteData = {
    "title": titleController.text,
    "content": _controller.document.toDelta().toJson(), 
    "color": selectedColor.value,
  };
  final userId = FirebaseAuth.instance.currentUser!.uid;

  if (widget.Noteid == null) {
    await FirebaseFirestore.instance
        .collection("users")
        .doc(userId)
        .collection("categories")
        .doc(widget.Folderid)
        .collection("notes")
        .add(noteData);
  } else {
    await FirebaseFirestore.instance
        .collection("users")
        .doc(userId)
        .collection("categories")
        .doc(widget.Folderid)
        .collection("notes")
        .doc(widget.Noteid)
        .set(noteData, SetOptions(merge: true));
  }

  Navigator.of(context).pop("updated");
}




Future<String?> uploadImageToCloudinary(File imageFile) async {
  final cloudName = 'dkcf8dklr';
  final uploadPreset = 'session3';
  final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

  final request = http.MultipartRequest('POST', url)
    ..fields['upload_preset'] = uploadPreset
    ..files.add(await http.MultipartFile.fromPath(
      'file',
      imageFile.path,
      contentType: MediaType('image', 'jpeg'),
    ));

  final response = await request.send();
  if (response.statusCode == 200) {
    final responseData = await response.stream.bytesToString();
    final jsonData = json.decode(responseData);
    return jsonData['secure_url'];
  } else {
    print('Upload failed: ${response.statusCode}');
    return null;
  }
}


Future<Color?> pickNoteColor(BuildContext context, Color initialColor) async {
  Color pickerColor = initialColor;

  List<Color> allColors = [...noteColors, ...darkNoteColors];

  return showDialog<Color>(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: Colors.black,
        title: const Text(
          'Pick a color!',
          style: TextStyle(color: Colors.white),
        ),
        content: SingleChildScrollView(
          child: BlockPicker(
            pickerColor: pickerColor,
            availableColors: allColors,
            onColorChanged: (color) {
              pickerColor = color;
            },
          ),
        ),
        actions: <Widget>[
          ElevatedButton(
            child: const Text('Got it'),
            onPressed: () {
              Navigator.of(context).pop(pickerColor);
            },
          ),
        ],
      );
    },
  );
}

@override
void dispose() {
  _editorFocusNode.dispose();
  titleController.dispose();
  descriptionController.dispose();
  _controller.dispose();
  super.dispose();
}

Color selectedColor = Color(0xffE9E6FB);
  @override
  Widget build(BuildContext context) {

    return WillPopScope(
        onWillPop: () async {
   
    await add_Note();

    return false; 
  },
      child: Scaffold(
                endDrawer: dr_awer(context),
      
         backgroundColor: selectedColor,
          resizeToAvoidBottomInset: true,
      
        appBar: AppBar(
       actions: [
      Builder(
        builder: (context) => IconButton(
          icon: Icon(Icons.menu_open,color: Colors.white,), 
          onPressed: () {
            Scaffold.of(context).openEndDrawer(); 
          },
        ),
      ),
        ],
            automaticallyImplyLeading: false,
            leading: IconButton(
      icon: Icon(Icons.arrow_back,color: const Color.fromARGB(255, 255, 255, 255),),
      onPressed: () {
        add_Note();
      //  Navigator.of(context).pop(); 
      },
         
        ),
            ),
       body: LayoutBuilder(
        builder: (context, constraints) {
      return SingleChildScrollView(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
             children: [
                QuillSimple(),
       
        titleTextField(),
      
      
        QuillEditor_fieldWthHint(),
        Padding(
      padding:  EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        
        children: [
          SizedBox(width: 20.w,),
      
          select_color(context),
      SizedBox(width: 170.w,),
      
       //cancel_button(context),
      
         add_photo(context),
      
         // save_button(),
      
        ],
      ),
        ),
         
        ]
      
            ),
          ),
        ),
      );
        },
      ),
      
      
      
      ),
    );
  }

  MaterialButton add_photo(BuildContext context) {
    return MaterialButton(
onPressed: () {
  FocusScope.of(context).unfocus(); // Close the keyboard if open
  showModalBottomSheet(
    context: context,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (context) => Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Add an Image", style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
          SizedBox(height:  20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.camera);
                },
                icon: Icon(Icons.camera_alt,color:Colors.white),
                label: Text("Camera",style: TextStyle(color: Colors.white),),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurpleAccent),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.gallery);
                },
                icon: Icon(Icons.photo,color:Colors.white ,),
                label: Text("Gallery",style: TextStyle(color: Colors.white),),
                style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE0BBE4)),
              ),
            ],
          ),
        ],
      ),
    ),
  );
},
child:Image.asset("assets/upload.png",width:30.w,height: 30.h,),
);
  }


  GestureDetector select_color(BuildContext context) {
    return GestureDetector(
onTap: () async {
final color = await pickNoteColor(context, selectedColor);
if (color != null) {
setState(() {
  selectedColor = color;
});
}
},
child: Container(
width:  50.w,
height: 50.h,
decoration: BoxDecoration(
color: selectedColor,
shape: BoxShape.circle,
border: Border.all(color: Colors.deepPurpleAccent, width: 2.w),
boxShadow: [
  BoxShadow(
    color: Colors.black12,
    blurRadius: 4.r,
    offset: Offset(2, 2),
  ),
],
),
child: Icon(
Icons.color_lens,
color: Colors.deepPurpleAccent, 
),
),
);
  }

  Padding QuillEditor_fieldWthHint() {
    return Padding(
  padding:  EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
  child: Stack(
    children: [
      Padding(
            padding: const EdgeInsets.all(12.0),
        child: Container(
          height:  400.h,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: quill.QuillEditor(
              controller: _controller,
              scrollController: ScrollController(),
              focusNode: _editorFocusNode,
    config: quill.QuillEditorConfig(
      embedBuilders: kIsWeb
          ? FlutterQuillEmbeds.editorWebBuilders()
          : FlutterQuillEmbeds.editorBuilders(
              imageEmbedConfig: QuillEditorImageEmbedConfig(
               imageProviderBuilder: (context, imageUrl) {
  if (imageUrl.startsWith('http')) {
    return NetworkImage(imageUrl); 
  } else if (imageUrl.startsWith('assets/')) {
    return AssetImage(imageUrl);
  } else if (imageUrl.startsWith('/')) {
    return FileImage(File(imageUrl));
  }
  return null;
}

              ),
            ),
    ),
            ),
          ),
        ),
      ),
      if (_controller.document.isEmpty())
        Padding(
  padding:  EdgeInsets.symmetric(horizontal: 28.w, vertical: 22.h),
          child: Text(
            "Write your note here...",
            style: TextStyle(

              color: Colors.grey.shade400,
              fontSize: 14.sp,
            ),
          ),
        ),
    ],
  ),
);
  }

  Padding titleTextField() {
    return Padding(
  padding:  EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
  child: TextField(
    controller: titleController,
    decoration: InputDecoration(
      labelText: "Title",
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
    ),
    maxLines: 1,
  ),
);
  }

  Padding QuillSimple() {
  return Padding(
    padding:  EdgeInsets.symmetric(horizontal: 16.w),
    child: Card(
      color:  const Color.fromARGB(255, 207, 187, 228),
      elevation: 2,
      child: ExpansionTile(
        title: Text("Formatting Options",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
        children: [
          Container(
            color: const Color.fromARGB(255, 207, 187, 228),
            child: quill.QuillSimpleToolbar(
              controller: _controller,
              config: quill.QuillSimpleToolbarConfig(
               iconTheme:quill.QuillIconTheme(
                
               iconButtonSelectedData: quill.IconButtonData(color: Colors.white)
               ),
               showBoldButton: true,
    showItalicButton: true,
    // showUnderLineButton: false, 
    showAlignmentButtons: true,
    showBackgroundColorButton: true,
  showDirection: false,
showCodeBlock: false,
showIndent: false,
showCenterAlignment: false,
showJustifyAlignment: false,
showRightAlignment: false,
showLeftAlignment: false,
showFontFamily: false,

    embedButtons: [],              ),
            ),
          ),
          
        ],
      ),
    ),
  );
}

}