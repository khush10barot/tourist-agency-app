import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'detail_screen.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  List<Map<String, dynamic>> _trips = [];

  //  the total price of all trips added together
  double _totalPrice = 0.0;

  @override
  void initState() {
    super.initState();
    _loadTrips(); // loads trips from database when screen opens
  }

  // all trips from the database and updates the screen.
  //async because database operations take a moment.
  Future<void> _loadTrips() async {
    // getAllTrips() returns a List of Maps from the database
    final trips = await DatabaseHelper.instance.getAllTrips();

    //the total price by adding up every trip's price
    double total = 0.0;
    for (var trip in trips) {
      total += trip['price']; // each trip is a Map, so we use ['price']
    }

    // setState() to rebuild the screen with new data
    setState(() {
      _trips = trips;
      _totalPrice = total;
    });
  }

  // Deletes a trip from the database then reloads the list
  Future<void> _deleteTrip(int id) async {
    await DatabaseHelper.instance.deleteTrip(id);
    _loadTrips(); // refresh the list after deleting
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: const Text(
          'Tourist Agency',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
      ),

      body: Column(
        children: [
          // price banner
          // BoxDecoration styles this container
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.teal.shade50,
              border: Border(
                bottom: BorderSide(color: Colors.teal.shade200, width: 2),
              ),
            ),
            child: Text(
              'Total trips ordered to-date: \$${_totalPrice.toStringAsFixed(2)}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
          ),

          // add trip button
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/detail',
                  arguments: null,
                ).then((_) => _loadTrips());
              },
              icon: const Icon(Icons.add),
              label: const Text('Add New Trip', style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                // BoxDecoration equivalent for buttons — rounded corners
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),

          // list of trips
          Expanded(
            child: _trips.isEmpty
                ? const Center(
                    child: Text(
                      'No trips yet. Add one!',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: _trips.length,
                    itemBuilder: (context, index) {
                      final trip = _trips[index]; // current trip Map
                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.teal.shade200,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade200,
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              // trip info on the left
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Trip name styled with bold
                                    Text(
                                      trip['name'],
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    // Destination
                                    Text(
                                      'Destination: ${trip['destination']}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    // Date
                                    Text(
                                      'Date: ${trip['date']}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    // price styled with underline
                                    Text(
                                      '\$${trip['price'].toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.teal,
                                        decoration: TextDecoration.underline,
                                        decorationColor: Colors.teal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // edit and delete button on the right side
                              Column(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.teal,
                                    ),
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        '/detail',
                                        arguments: trip, // pass trip to edit
                                      ).then((_) => _loadTrips());
                                    },
                                  ),

                                  // delete button removing the trip
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () {
                                      _deleteTrip(trip['id']);
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
