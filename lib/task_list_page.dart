import 'dart:developer';

import 'package:flutter/material.dart';
import '../models/task.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/tasks_service.dart';
import 'login_page.dart';



class TaskListPage extends StatefulWidget {

  
  @override
  _TaskListPageState createState() => _TaskListPageState();
}



class _TaskListPageState extends State<TaskListPage> {
  
 

  final TaskService taskService = TaskService();
   String username = "Guest";
  late Future<List<Task>> taskListFuture;

 

  /*
  @override
  void initState() {
    super.initState();

    //load tasks
    taskListFuture = taskService.getTasks();

    //load username from token
      getUsername().then((value) {
    setState(() {
      username = value ?? "Guest"; // Default if username is null
    });
  });
  }*/



  @override
void initState() {
  super.initState();
  taskListFuture = taskService.getTasks();
   taskService.loadUsername().then((savedName) {
      setState(() {
        username = savedName ?? "Guest";
      });
   });
}


  void refreshTasks() {
    setState(() {
      taskListFuture = taskService.getTasks();
    }); 
  }

 
  
  



  // Logout function
  void logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove("token"); // remove saved token

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
    );
  }




  //Add Task
  void addTaskDialog() {
    TextEditingController titleController = TextEditingController();
    TextEditingController descController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Add New Task"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(labelText: "Title"),
              ),
              TextField(
                controller: descController,
                decoration: InputDecoration(labelText: "Description"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isNotEmpty && descController.text.isNotEmpty) {
                  await taskService.addTask(Task(
                    title: titleController.text,
                    description: descController.text,
                    status: "Pending",
                  ));
                  Navigator.pop(context);
                  refreshTasks();
                }
              },
              child: Text("Add"),
            ),
          ],
        );
      },
    );
  }





    // Edit Task Dialog
  void editTaskDialog(Task task) {
    TextEditingController titleController = TextEditingController(text: task.title);
    TextEditingController descController = TextEditingController(text: task.description);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Edit Task"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(labelText: "Title"),
              ),
              TextField(
                controller: descController,
                decoration: InputDecoration(labelText: "Description"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isNotEmpty && descController.text.isNotEmpty) {
                  await taskService.updateTaskdetails(
                            task.id!,
                            titleController.text,
                            descController.text,
                            task.status, // or "pending"/"completed" as you prefer
                  );
                  Navigator.pop(context);
                  refreshTasks();
                }
              },
              child: Text("Update"),
            ),
          ],
        );
      },
    );
  }







  
  void toggleStatus(Task task) async {
    String newStatus = task.status == "Pending" ? "Completed" : "Pending";
    await taskService.updateTaskStatus(task.id!, newStatus);
    refreshTasks();
  }




  //delete task
  void deleteTask(Task task) async {
    await taskService.deleteTask(task.id!);
    refreshTasks();
  }


//edit username
void _showEditNameDialog() {
  TextEditingController nameController = TextEditingController(text: username);

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text("Edit Name"),
        content: TextField(
          controller: nameController,
          decoration: InputDecoration(labelText: "Name"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              String newName = nameController.text.trim();
              if (newName.isNotEmpty) {
                await (newName);
                Navigator.pop(context);
              }
            },
            child: Text("Save"),
          ),
        ],
      );
    },
  );
}












  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
    appBar: PreferredSize(
  preferredSize: const Size.fromHeight(100), // gives enough vertical space
  child: AppBar(
    backgroundColor: Colors.white,
    elevation: 0,
    toolbarHeight: 100, // 👈 expand the height
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start, // align to left
      children: [
        // 🔹 App name on first line

       Container(   
          margin: const EdgeInsets.only(top: 8), // 👈 Adds top space
         

        child:const Text(
          "T r u s t +",
          style: TextStyle(
            color: Color.fromARGB(255, 1, 5, 28),
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
       ),
        const SizedBox(height: 15),

        // 🔹 Username + Avatar moved to next line
        InkWell(
          onTap: _showEditNameDialog, // tap to edit name
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: const AssetImage('assets/profile.jpg'),
                backgroundColor: const Color.fromARGB(255, 19, 115, 179),
              ),
              const SizedBox(width: 8),
              Text(
                username,
                style: const TextStyle(
                  color: Color.fromARGB(255, 17, 16, 16),
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
             
                  
                ),
              ),
            ],
          ),
        ),
      ],
    ),

      bottom: const PreferredSize(
    preferredSize: Size.fromHeight(1.0),
    child: Divider(
      height: 0,
      thickness: 0,
      color: Colors.black, // 👈 black line here
    ),
  ),

    // 🔹 Logout button stays on right side
    actions: [
      Container(
        margin: const EdgeInsets.only(right: 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: const Icon(Icons.logout, color: Colors.black),
          onPressed: logout,
          tooltip: "Logout",
        ),
      ),
    ],
  ),
),





      body:Column(
        
         children: [
          
          SizedBox(height: 16),

          Expanded(

            child:
        
         FutureBuilder<List<Task>>(
        future: taskListFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("No tasks found"));
          }

          List<Task> tasks = snapshot.data!;

          return ListView.builder(
            
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              Task task = tasks[index];
          



              return Card(
                margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  title: Text(task.title,
                      style: TextStyle(
                        decoration: task.status == "Completed"
                            ? TextDecoration.lineThrough
                            : null,
                      )),
                  subtitle: Text(task.description),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          task.status == "Pending"
                              ? Icons.check_box_outline_blank
                              : Icons.check_box,
                          color: task.status == "Pending"
                              ? Colors.grey
                              : Colors.green,
                        ),
                        onPressed: () => toggleStatus(task),
                      ),


                   // Update Task Button
                      IconButton(
                        icon: Icon(Icons.edit, color: const Color.fromARGB(255, 33, 243, 75)),
                        onPressed:()=>editTaskDialog(task),
                      ),





                      IconButton(
                        icon: Icon(Icons.delete, color: const Color.fromARGB(255, 231, 22, 7)),
                        onPressed: () => deleteTask(task),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),

          ),
         ],
      ),
    
      




      floatingActionButton: FloatingActionButton(
        onPressed: addTaskDialog,
        child: Icon(Icons.add,   color: const Color.fromARGB(255, 8, 1, 56),  ),
        backgroundColor: Color.fromARGB(255, 241, 241, 242),
      ),

bottomNavigationBar: Container(
  decoration: BoxDecoration(
    border: Border(
      top: BorderSide(
        color: Colors.black, // line color
        width: 0, // line thickness
      ),
    ),
  ),
  child: BottomNavigationBar(
   // currentIndex: _selectedIndex,
   // onTap: _onItemTapped,
    selectedItemColor: Colors.blueAccent,
    unselectedItemColor: const Color.fromARGB(255, 5, 5, 5),
    backgroundColor: const Color.fromARGB(255, 245, 247, 249),
    type: BottomNavigationBarType.fixed,
    items: [
      BottomNavigationBarItem(
        icon: Icon(Icons.home_outlined),
        label: 'Home',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.chat_bubble_outline),
        label: 'Chat',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.favorite_outline),
        label: 'Grind',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.person_outline),
        label: 'Profile',
      ),
    ],
  ),
)
    );

  
  }
  

}
