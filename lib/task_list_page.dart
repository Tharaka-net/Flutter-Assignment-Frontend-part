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
   String username = "";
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


  taskService.getUsername().then((value) {
    setState(() {
      username = value ?? "Guest";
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




  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
       title: Text(username, style:TextStyle(color:Colors.white)),
 


        backgroundColor: Color.fromARGB(255, 2, 21, 42),

        actions: [
          Container(
            margin: EdgeInsets.only(right: 10), // optional spacing
            decoration: BoxDecoration(
              color: Colors.white, // background color
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(Icons.logout, color: Colors.black), // icon color
              onPressed: logout,
              tooltip: "Logout",
            ),
          ),
        ],

      ),




      body: FutureBuilder<List<Task>>(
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
      floatingActionButton: FloatingActionButton(
        onPressed: addTaskDialog,
        child: Icon(Icons.add,   color: Colors.white,  ),
        backgroundColor: Color.fromARGB(255, 2, 21, 42),
      ),
    );
  }
  

}
