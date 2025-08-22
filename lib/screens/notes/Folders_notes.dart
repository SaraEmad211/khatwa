
// ignore_for_file: file_names, camel_case_types, non_constant_identifier_names, use_build_context_synchronously

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:session3/package/LoadingScreen.dart';
import 'package:session3/package/drawer.dart';
import 'package:session3/screens/notes/folder.dart';
// import 'package:session3/package/backbutton.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Folders_notes extends StatefulWidget {

  const Folders_notes({super.key});

  @override
  State<Folders_notes> createState() => _Folders_notesState();
}

class _Folders_notesState extends State<Folders_notes> {
  final TextEditingController titleController = TextEditingController();
final TextEditingController searchController = TextEditingController();
String searchQuery = "";
bool isloading=true;
bool border=false;
    List<QueryDocumentSnapshot> data=[];
    String selectedimage="assets/folders.png";
List <String> folderimages=[
  "assets/code-girl-folder_99393.png",
  "assets/codefolder_99364.png",
  "assets/data-leak.png",
  "assets/flames.png",
  "assets/folder (1).png",
  "assets/folder (2).png",
  "assets/folder (3).png",
  "assets/folder (4).png",
  "assets/folder (5).png",
"assets/folder.png",
"assets/folders.png",
"assets/gallery.png",
"assets/open-folder.png"
];
CollectionReference<Map<String, dynamic>>? collection;

Set<String> selectedFolders = {};
 void toggleSelectAll() {
  setState(() {
    if (selectedFolders.length == data.length) {
      selectedFolders.clear(); 
    } else {
      selectedFolders = data.map((folder) => folder.id).toSet(); 
    }
  });
}
void toggleSelection(String folderId) {
  setState(() {
    if (selectedFolders.contains(folderId)) {
      selectedFolders.remove(folderId);
    } else {
      selectedFolders.add(folderId);
    }
  });
}
List<QueryDocumentSnapshot> filteredData=[];

   Future<void> deleteSelectedfolders() async {
  final batch = FirebaseFirestore.instance.batch();
  for (String folderId in selectedFolders) {
    final docRef = collection!
        .doc(folderId);

    batch.delete(docRef);
  }

  await batch.commit();
  selectedFolders.clear();
  getData(); 
}
    Future addFolder()async{
      if( titleController.text==""){
         AwesomeDialog(
            context: context,
            dialogType: DialogType.error,
            animType: AnimType.rightSlide,
            title: 'empty title',
            desc: 'please enter title',
            dialogBackgroundColor: Color(0xffEDE8FA),
             titleTextStyle: TextStyle(
    color: Colors.red, 
    fontWeight: FontWeight.bold,
    fontSize: 20.sp,
  ), descTextStyle: TextStyle(
    color: Colors.black, 
    fontSize: 16.sp,
  ),
  btnOkColor: Colors.deepPurpleAccent,
            btnOkOnPress: () {},
            ).show();
            return ;
      }
        await collection!.add({
    "name": titleController.text,
    "cover": selectedimage,
    //"createdAt": Timestamp.now(),
  });

       Navigator.of(context).pop();
       getData();

  titleController.clear();    }
   getData() async {
  QuerySnapshot<Map<String, dynamic>> result = await collection!.get();
  data.clear();
  data.addAll(result.docs);
  if (mounted) {
    setState(() {isloading=false;});
  }
   filteredData = data.where((folder) {
  final name = folder['name'].toString().toLowerCase();
  final query = searchQuery.toLowerCase();
  return name.contains(query);
}).toList();

  }

Future<void> updateFolder(String folderId, String newName, String newCover) async {
  await collection!.doc(folderId).update({
    "name": newName,
    "cover": newCover,
  });
  getData();
}

void editFolderDialog(QueryDocumentSnapshot folder) {
  String tempSelectedImage = folder["cover"];
  TextEditingController editController = TextEditingController(text: folder["name"]);

  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            backgroundColor: Color(0xffEDE8FA),
            title: Text("Edit Folder"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
               
                TextField(
                  controller: editController,
                  decoration: InputDecoration(labelText: "Title"),
                  maxLines: 1,
                ),
                SizedBox(
                  height: 150.h,
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4, mainAxisSpacing: 5, crossAxisSpacing: 5),
                    itemCount: folderimages.length,
                    itemBuilder: (context, index) {
                      return MaterialButton(
                        child: Container(
                          decoration: BoxDecoration(
                            border: tempSelectedImage == folderimages[index]
                                ? Border.all(color: Colors.red, width: 2.w)
                                : null,
                          ),
                          child: Image.asset(folderimages[index]),
                        ),
                        onPressed: () {
                          setStateDialog(() {
                            tempSelectedImage = folderimages[index];
                          });
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
            actions: [
              // Cancel
              TextButton(
                       style: ElevatedButton.styleFrom(
      backgroundColor: Colors.red,
          foregroundColor: Colors.white, 
      
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.r),
      ),
        ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text("Cancel"),
              ),
              // Save
              ElevatedButton(
                       style: ElevatedButton.styleFrom(
      backgroundColor: Colors.deepPurpleAccent,
          foregroundColor: Colors.white, 
      
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.r),
      ),
        ),
                onPressed: () async {
                  await updateFolder(folder.id, editController.text, tempSelectedImage);
                  Navigator.of(context).pop();
                },
                child: Text("Save"),
              ),
            ],
          );
        },
      );
    },
  );
}



    @override
  void initState() {
    super.initState();
    final String userId = FirebaseAuth.instance.currentUser!.uid;
  collection = FirebaseFirestore.instance
      .collection("users")
      .doc(userId)
      .collection("categories");

    getData();
  }
  @override
  Widget build(BuildContext context) {
 if (isloading) {
    return LoadingScreen(message: "Loading folders...",);
  }
    return Scaffold(
              endDrawer: dr_awer(context),

    appBar: AppBar(
  // leading: backbutton (context),
   actions: [ 
   
  
    if (data.isNotEmpty)
       Tooltip(
  message: data.length == selectedFolders.length ? "Deselect All" : "Select All",
  child: MaterialButton(
    onPressed: toggleSelectAll,
    
    child: Image.asset(
      selectedFolders.length == data.length ? "assets/remove.png" : "assets/select.png",
      width: 30.w,
      height: 30.h
,
    ),
  ),
)
     ,Builder(
      builder: (context) => IconButton(
        icon: Icon(Icons.menu_open,color: Colors.white,), 
        onPressed: () {
          Scaffold.of(context).openEndDrawer(); 
        },
      ),
    ),
  ],
  title: Row(
    children: [
      Text("Folders",style: TextStyle(color: Colors.white,fontSize: 25.sp,fontWeight: FontWeight.bold),),
    //Icon(Icons.folder,color: Colors.white,)
    ],
  ),
),
      body: Column(
        children: [
          Padding(
  padding: const EdgeInsets.all(8.0),
  child: TextField(
    controller: searchController,
    decoration: InputDecoration(
      hintText: "Search folders...",
      prefixIcon: Icon(Icons.search),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
    ),
    onChanged: (value) {
      setState(() {
 searchQuery = value.toLowerCase();
      filteredData = data.where((folder) {
        final name = folder['name'].toString().toLowerCase();
        return name.contains(searchQuery);
      }).toList();      });
    },
  ),
),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 30,
                mainAxisSpacing: 10,
              ),
              itemCount: filteredData.length,
              itemBuilder: (context, index) {
                final folderId = filteredData[index].id;
                final isSelected = selectedFolders.contains(folderId);
            
                return GestureDetector(
            onTap: () async {
              if (selectedFolders.isNotEmpty) {
                toggleSelection(folderId);
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Folder(Folderid: filteredData[index].id),
                  ),
                );
              }
            },
            onLongPress: () {
              toggleSelection(folderId);
            },
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isSelected ? Colors.red : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      children: [
                        Image.asset(filteredData[index]["cover"], scale: 6),
                        Text(filteredData[index]["name"])
                      ],
                    ),
                  ),
                     Positioned(
              top:5,
              right: 5,
              child: IconButton(
                icon: Icon(Icons.edit, color: Colors.blue),
                onPressed: () {
                  editFolderDialog(filteredData[index]);
                },
              ),
            ),
                  if (isSelected)
                    Positioned(
                      top: 5,
                      right: 5,
                      child: Icon(
                        Icons.check_circle,
                        color: Colors.red,
                        size: 24,
                      ),
                    ),
                ],
              ),
            ),
                );
              },
            ),
            
            ),
          ),
        ],
      ),

         floatingActionButton:selectedFolders.isEmpty
    ? Padding(
      padding: const EdgeInsets.only(right: 135.0),
      child: FloatingActionButton(
        //  backgroundColor: Colors.deepPurpleAccent,
      
        onPressed: (){
      
      showDialog(context: context, 
      builder: (context){
        String tempSelectedImage = selectedimage;
        return StatefulBuilder(
      builder: (context, setStateDialog) {
        return AlertDialog(
          backgroundColor: Color(0xffEDE8FA),
        title: Text("Add Folder"),
        content: Column(
         mainAxisSize: MainAxisSize.min,
         children: [
        
          TextField(
            controller: titleController,
                  decoration: InputDecoration(labelText: "Title"),
                   maxLines: 1
                ),
               SizedBox(
                height: 150.h,
                 child: GridView.builder(gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4),
                 itemCount: folderimages.length,
                  itemBuilder: (context,index){
                    return MaterialButton(
                     child: Container(
                      decoration: BoxDecoration(
                          border: tempSelectedImage == folderimages[index]
                  ? Border.all(color: const Color.fromARGB(255, 237, 4, 4), width: 2.w)
                  : null,
                      ),
                      child: Image.asset(folderimages[index])),
                      onPressed: (){
                           setStateDialog(() {
          tempSelectedImage = folderimages[index];
                 
                           });
                      },);
                  }),
               )
               
        ],),
        actions: [
          TextButton(
            style: ElevatedButton.styleFrom(
      backgroundColor: Colors.red,
      foregroundColor: Colors.white, 
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.r),
      ),
        ),
                onPressed: () => Navigator.of(context).pop(), 
                child: Text("Cancel"),
              ),
              ElevatedButton(
                  style: ElevatedButton.styleFrom(
      backgroundColor: Colors.deepPurpleAccent,
          foregroundColor: Colors.white, 
      
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.r),
      ),
        ),
                onPressed: () {
                 
                selectedimage=tempSelectedImage;
      
                  addFolder();
                },
                child: Text("Save"),
              ),
        ],
        );
      }
        );
      
      });
      
           },
               child: Image.asset("assets/add.png"),
      ),
    ):
         Padding(
      padding: const EdgeInsets.only(right: 135.0),
           child: FloatingActionButton(
                   child: Image.asset("assets/delete.png"),
                   onPressed: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                backgroundColor: Color(0xffEDE8FA),
                title: Text("Delete Selected folders"),
                content: Text("Are you sure you want to delete ${selectedFolders.length} folders?"),
                actions: [
                  ElevatedButton(
            style: ButtonStyle(
           backgroundColor: WidgetStateProperty.all(Colors.deepPurple),
             ),                  onPressed: () => Navigator.of(context).pop(false),
                    child: Text("Cancel",style: TextStyle(color: Colors.white),),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text("Delete"),
                  ),
                ],
              ),
            );
           
            if (confirm == true) {
              await deleteSelectedfolders();
            }
                   },
                 ),
         ),

    );
  }


}