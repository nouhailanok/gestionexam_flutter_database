import 'package:flutter/material.dart';
import 'database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.database;

  runApp(MaterialApp(
    home: MyApp(),
  ));
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  TextEditingController controller = TextEditingController();

  List<Map<String, dynamic>> exams = [];

  @override
  void initState() {
    super.initState();
    refreshExams();
  }

  // afficher étudiants
  void refreshExams() async {

    final data = await DatabaseHelper.instance.getExams();

    setState(() {
      exams = data;
    });
  }

  // ajouter étudiant
  void addExam() async {

    if (controller.text.isEmpty) return;

    await DatabaseHelper.instance.insertExam(controller.text);

    controller.clear();

    refreshExams();
  }

  // supprimer étudiant
  void deleteExam(int id) async {

    await DatabaseHelper.instance.deleteExam(id);

    refreshExams();
  }

  // modifier étudiant
  void editExam(int id, String name) {
    TextEditingController editController = TextEditingController(text: name);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Modifier Exam"),
          content: TextField(
            controller: editController,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              child: Text("Annuler"),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            ElevatedButton(
              child: Text("Modifier"),
              onPressed: () async {
                // Empêche les noms vides
                if (editController.text.isEmpty) return;

                // Met à jour la base de données
                await DatabaseHelper.instance.updateExam(
                  id,
                  editController.text,
                );

                // Ferme la boîte de dialogue
                Navigator.pop(context);

                // Recharge la liste des étudiants pour voir le changement
                refreshExams();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      home: Scaffold(

        appBar: AppBar(
          title: Text("Gestion des Exam"),
        ),

        body: Padding(
          padding: EdgeInsets.all(20),

          child: Column(
            children: [

              Row(
                children: [

                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        labelText: "Nom Exam",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),

                  SizedBox(width: 10),

                  ElevatedButton(
                    onPressed: addExam,
                    child: Text("Ajouter"),
                  )

                ],
              ),

              SizedBox(height: 20),

              Expanded(
                child: ListView.builder(
                  itemCount: exams.length,
                  itemBuilder: (context, index) {

                    final exam = exams[index];

                    return ListTile(

                      leading: Text(exam['id'].toString()),

                      title: Text(exam['exam_name']),

                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          IconButton(
                            icon: Icon(Icons.edit),
                            onPressed: () {
                              editExam(
                                  exam['id'], exam['exam_name']);
                            },
                          ),

                          IconButton(
                            icon: Icon(Icons.delete),
                            onPressed: () {
                              deleteExam(exam['id']);
                            },
                          ),

                        ],
                      ),
                    );
                  },
                ),
              )

            ],
          ),
        ),
      ),
    );
  }
}