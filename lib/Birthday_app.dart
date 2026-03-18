import 'package:flutter/material.dart';
import 'event_table.dart';
import 'event.dart';

class Birthday {
  final String name;
  final DateTime date;

  Birthday({required this.name, required this.date});
}

class BirthdayApp extends StatefulWidget {
  @override
  _BirthdayAppState createState() => _BirthdayAppState();
}

class _BirthdayAppState extends State<BirthdayApp> {
  // Controllers
  TextEditingController nameController = TextEditingController();
  TextEditingController dateController = TextEditingController();

  // List of birthdays
  List<Birthday> birthdays = [];

  // Selected date
  DateTime selectedDate = DateTime.now();

  // SnackBar helper
  _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  // Date picker
  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
        dateController.text =
        "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
      });
    }
  }

  // Add event to calendar
  void setEvent(String name, DateTime date) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final event = Event("$name Birthday");

    if (kEventSource[normalizedDate] == null) {
      kEventSource[normalizedDate] = [event];
    } else {
      kEventSource[normalizedDate]!.add(event);
    }

    setState(() {
      kEvents.addAll(kEventSource);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Gfg Birthday Reminder'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Container(
          height: 400,
          width: 400,
          child: DecoratedBox(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("/balloons.png"),
                fit: BoxFit.cover,
              ),
            ),
            child: ListView.builder(
              itemCount: birthdays.length,
              itemBuilder: (context, index) {
                Birthday birthday = birthdays[index];
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey,
                        offset: const Offset(1.0, 1.0),
                        blurRadius: 2.0,
                        spreadRadius: 2.0,
                      ),
                    ],
                  ),
                  margin: EdgeInsets.all(10),
                  child: ListTile(
                    title: Text(birthday.name),
                    subtitle: Text(
                        '${birthday.date.day}/${birthday.date.month}/${birthday.date.year}'),
                    trailing: const Icon(Icons.cake),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        onPressed: () {
          nameController.clear();
          dateController.clear();

          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                scrollable: true,
                title: const Text('Add new Birthday 🎉'),
                content: SizedBox(
                  height: 265,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.person_2_rounded),
                          const SizedBox(width: 10),
                          Flexible(
                            child: TextField(
                              controller: nameController,
                              decoration: const InputDecoration(labelText: 'Name'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => _selectDate(context),
                            child: const Icon(Icons.calendar_today),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: TextField(
                              controller: dateController,
                              readOnly: true,
                              decoration:
                              const InputDecoration(labelText: 'Picked Date'),
                              onTap: () => _selectDate(context),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          if (nameController.text.isEmpty) {
                            _showSnackBar('Make sure name is provided.');
                          } else {
                            Birthday newBirthday = Birthday(
                              name: nameController.text,
                              date: selectedDate,
                            );

                            setState(() {
                              birthdays.add(newBirthday);
                            });

                            Navigator.pop(context);
                            _showSnackBar('Birthday added 🎉');
                            setEvent(nameController.text, selectedDate);
                          }
                        },
                        child: const Text('Add Birthday'),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text("View Events"),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => EventsTable()),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        tooltip: "Add Birthday",
        child: const Icon(Icons.add),
      ),
    );
  }
}
