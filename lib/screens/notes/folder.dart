import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:session3/package/LoadingScreen.dart';
import 'package:session3/screens/notes/Note.dart';
import 'package:session3/package/drawer.dart';
import 'package:session3/package/backbutton.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Folder extends StatefulWidget {
  // ignore: non_constant_identifier_names
  final String Folderid;
  // ignore: non_constant_identifier_names
  const Folder({super.key,required  this.Folderid});

  @override
  State<Folder> createState() => _FolderState();
}

class _FolderState extends State<Folder> {
  bool isloading=true;
  @override
  void initState() {
    super.initState();
    getNotes();
     filteredData = List.from(allData);

  searchController.addListener(() {
    filterData(searchController.text);
  });
  }
  void filterData(String query) {
  if (query.isEmpty) {
    setState(() {
      filteredData = List.from(allData);
    });
  } else {
    setState(() {
      filteredData = allData
          .where((folder) =>
             folder["title"].toString().toLowerCase().contains(query.toLowerCase())
)
          .toList();
    });
  }
}

       List<QueryDocumentSnapshot<Map<String, dynamic>>> notes=[];
Set<String> selectedNotes = {};


getNotes() async {
  final String userId = FirebaseAuth.instance.currentUser!.uid;
  QuerySnapshot<Map<String, dynamic>> result = await FirebaseFirestore.instance
      .collection("users")
      .doc(userId)
      .collection("categories")
      .doc(widget.Folderid)
      .collection("notes")
      .get();

  notes.clear();
  notes.addAll(result.docs);
    allData = List.from(notes); 
  filteredData = List.from(notes); 
  setState(() {
    isloading=false;
  });
}

  
  void toggleSelectAll() {
  setState(() {
    if (selectedNotes.length == notes.length) {
      selectedNotes.clear(); 
    } else {
      selectedNotes = notes.map((note) => note.id).toSet(); 
    }
  });
}

@override
void dispose() {
  searchController.dispose();
  super.dispose();
}

void toggleSelection(String noteId) {
  setState(() {
    if (selectedNotes.contains(noteId)) {
      selectedNotes.remove(noteId);
    } else {
      selectedNotes.add(noteId);
    }
  });
}
       Future<void> deleteSelectedNotes() async {
  final batch = FirebaseFirestore.instance.batch();

  for (String noteId in selectedNotes) {
    final docRef = FirebaseFirestore.instance
    .collection("users")
    .doc(FirebaseAuth.instance.currentUser!.uid)
    .collection("categories")
    .doc(widget.Folderid)
    .collection("notes")
    .doc(noteId);


    batch.delete(docRef);
  }

  await batch.commit();
  selectedNotes.clear();
  getNotes(); 
}
Color getNoteColor(QueryDocumentSnapshot<Map<String, dynamic>> note) {
  if (note.data().containsKey("color")) {
    final raw = note["color"];
    if (raw is int) {
      return Color(raw);
    }
  }
  return Color(0xff4C54BC); 
}
TextEditingController searchController = TextEditingController();
List filteredData = [];
List allData = []; 
  @override
  Widget build(BuildContext context) {
if (isloading) {
    return LoadingScreen(message: "Loading notes...",);
  }
    return Scaffold(
              endDrawer: dr_awer(context),

      appBar: AppBar(  title: Text("Notes",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),),
      leading: backbutton (context),
  actions: [
 
  
    if (notes.isNotEmpty)
     Tooltip(
  message: selectedNotes.length == notes.length ? "Deselect All" : "Select All",
  child: MaterialButton(
    onPressed: toggleSelectAll,
    
    child: Image.asset(
      selectedNotes.length == notes.length ? "assets/remove.png" : "assets/select.png",
      width: 30.w,
      height: 30.h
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
  ],),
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
      ),
    ),

          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
            
                return GridView.builder(
             padding: EdgeInsets.all(10),         
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.2, 
                  ),
                    itemCount: filteredData.length,
                  itemBuilder: (context, index) {
              final noteId = filteredData[index].id;
              final isSelected = selectedNotes.contains(noteId);
            
              return GestureDetector(
                onTap: () async {
            if (selectedNotes.isNotEmpty) {
              toggleSelection(noteId);
            } else {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Note(
                    Folderid: widget.Folderid,
                    Noteid: noteId,
                  ),
                ),
              );
              if (result == "updated") {
                getNotes();
              }
            }
                },
                onLongPress: () {
            toggleSelection(noteId);
                },
                child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.r),
              side: BorderSide(
                color: isSelected ? Colors.red : Colors.transparent,
                width:  2.w,
              ),
            ),
            child: Container(
              height: 200.h,
              decoration: BoxDecoration(
                color:getNoteColor(filteredData[index]),
                borderRadius: BorderRadius.circular(15.r),
              ),
              padding: EdgeInsets.all(10),
              child: Stack(
                children: [
                  Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
            " ${filteredData[index]["title"]}",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16.sp,
            ),
                ),
                SizedBox(height: 8.h,),
                Expanded(
            child: buildNotePreview(filteredData[index]["content"]),
                ),
              ],
            ),
            
                  if (isSelected)
                    Align(
                      alignment: Alignment.topRight,
                      child: Checkbox(
                        value: true,
                        onChanged: (value) {
                          toggleSelection(noteId);
                        },
                      ),
                    ),
                ],
              ),
            ),
                ),
              );
            },
            );
              }
            ),
          ),
        ],
      ),
             floatingActionButton: selectedNotes.isEmpty
    ? FloatingActionButton(
        child: Image.asset("assets/add.png"),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Note(Folderid: widget.Folderid),
            ),
          );
          if (result == "updated") {
            getNotes();
          }
        },
      )
    : FloatingActionButton(
        child: Image.asset("assets/delete.png"),
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text("Delete Selected Notes"),
              content: Text("Are you sure you want to delete ${selectedNotes.length} notes?"),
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
            await deleteSelectedNotes();
          }
        },
      ),


    );
  }
}

Widget buildNotePreview(dynamic content) {
  try {
    final List<Map<String, dynamic>> ops = List<Map<String, dynamic>>.from(content);
    final firstOp = ops.first;

    if (firstOp['insert'] is String) {
      String text = firstOp['insert'];
      return Text(
        text.trim(),
        style: TextStyle(fontSize: 14.sp, color: const Color.fromARGB(255, 0, 0, 0)),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      );
    } else if (firstOp['insert'] is Map && firstOp['insert'].containsKey('image')) {
      String imageUrl = firstOp['insert']['image'];
     return ClipRRect(
  borderRadius: BorderRadius.circular(8.r),
  child: AspectRatio(
    aspectRatio: 4 / 3, 
    child: Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image),
    ),
  ),
);

    } else {
      return Text(
        '[Unsupported content]',
        style: TextStyle(color: Colors.grey),
      );
    }
  } catch (e) {
    return Text(
      '[Error loading preview]',
      style: TextStyle(color: Colors.red),
    );
  }
}
