import 'dart:async';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:f_absensi/login.dart';

import './providers/global_state.dart';

import 'package:http/http.dart' as http;


class MyHomePage extends ConsumerStatefulWidget {
  const MyHomePage({super.key});

  @override
  ConsumerState<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends ConsumerState<MyHomePage> {
  late Future<bool>? loggedIn;
  late Future<dynamic> alphaList;
  late Future<dynamic> messages;
  late List<Map<String, dynamic>> _messages;
  late Future<List<dynamic>> _future;
  
  String displayMode = "alphaList";

  Timer? _timer;

  
  Future<dynamic> getMessages() async {
    final supabase = Supabase.instance.client;
    final globalState = ref.read(globalStateProvider);
    final other = globalState.other;

    var messages = supabase.from('messages').select().eq('receiver_id',other.uid);

    try {
      final response = await supabase
        .from('messages')
        .select()
        .eq('receiver_id', other.uid);

      setState(() {
        _messages = response as List<Map<String, dynamic>>;
      });
    } 
    catch (e) {
      print(e);
    }

    return messages as PostgrestFilterBuilder<List<Map<String, dynamic>>>;

    // return messages as Future<PostgrestResponse<List<Map<String, dynamic>>>>;
  }

  Future<http.Response> getAlphaList() async {
    final globalState = ref.read(globalStateProvider);
    final other = globalState.other;
    Uri url = Uri.parse("https://absensi.lerynsoftware.com/api/mobile/onalpha/${other.companyId}");

    var response = http.get(url);

    try {
      await response;
    } 
    catch (e) {
      print(e);
    }

    return response;
  }
  
  makeText(Map<String,dynamic> val){
    final txt = "${val['employee_name']} telah melakukan ${val['action_type']} pada pukul ${val['action_time']}";

    return val['on_office'] as bool ? txt : "$txt di luar lokasi kantor";
  }

  Future<void> fetch() async {
    setState(() {
      alphaList = getAlphaList();
    });
  }

  Future<void> fetchMessages() async {
    setState(() {
      messages = getMessages();
    });
  }

  Future<void> isLoggedIn(bool v) async {
    setState(() {
      loggedIn = Future.value(v);
    });
  }



  @override
  void initState() {
    super.initState();
    _future = Future.wait([
      getAlphaList(),
      getMessages()
    ])
    .then((value) {
      return value;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget SplashScreen(loggedIn) {
    _timer = Timer(const Duration(seconds: 8), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    });

    return Center(child: CircularProgressIndicator());
  }
  
  Widget _alphaList(http.Response response){
    final list = jsonDecode(response.body);

    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5), // Warna background sama seperti Figma
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SingleChildScrollView(
                child:Column(
                  children:[
                    Container(
                      margin: EdgeInsets.symmetric(horizontal:16), // jarak semua sisi
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          setState((){
                            displayMode = "messages";
                          });
                        },
                        child: Text('Messages'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black, // warna background tombol
                          foregroundColor: Colors.white, // warna teks
                          padding: EdgeInsets.symmetric(vertical: 16), // tinggi tombol
                        ),
                      ),
                    ),
                    SizedBox(height: 10),

                    list.length < 1 ? Text("all employee has been signed in") : SizedBox(),

                    ...list.map((item){
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Nama di kiri
                              Text(
                                item['nama_pegawai'],
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              // Foto bulat di kanan
                              CircleAvatar(
                                radius: 24, // ukuran lingkaran
                                backgroundImage: NetworkImage(item['foto_pegawai']),
                                backgroundColor: Colors.grey[200],
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList()                    
                  ]
                )
              )
            ],
          ),
        )
      )
    );
  }

  Widget messageList(){
    final supabase = Supabase.instance.client;
    final other = ref.read(globalStateProvider).other;

    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5), // Warna background sama seperti Figma
      body:StreamBuilder<List<Map<String, dynamic>>>(
        stream:supabase
          .from('messages')
          .stream(primaryKey: ['id'])
          .eq('receiver_id', other.uid) // filter berdasarkan key tertentu
          .execute(),
        builder:(context,snapshot){
          if (snapshot.hasError) {
            return Center(child: Text('something went wrong'));
          }
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }
          else{
            final messages = snapshot.data!;
            return SingleChildScrollView(
        child:Padding(
          padding: const EdgeInsets.all(20),
          child:Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SingleChildScrollView(
                child:Column(
                  children:[
                    Container(
                      margin: EdgeInsets.symmetric(horizontal:16), // jarak semua sisi
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          setState((){
                            displayMode = "alphaList";
                            _future = Future.wait([
                              getAlphaList()
                            ]);                        
                          });
                        },
                        child: Text('Alpha List'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black, // warna background tombol
                          foregroundColor: Colors.white, // warna teks
                          padding: EdgeInsets.symmetric(vertical: 16), // tinggi tombol
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    ...messages.map((item){
                      return Card(
                        elevation: 4, // shadow seperti card di Bootstrap
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8), // sudut membulat
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Nama di kiri
                              Expanded(
                                child: Text(
                                  makeText(item),
                                  softWrap: true,
                                ),
                              ),
                              // Foto bulat di kanan
                              CircleAvatar(
                                radius: 24, // ukuran lingkaran
                                backgroundImage: NetworkImage(item['image']),
                                backgroundColor: Colors.grey[200],
                              ),
                            ],
                          ),
                        )
                      );
                    }).toList()            
                  ]
                )
              )
            ],
          )
        )
      );
          }

        }
      )

    );
  }

  @override
  Widget build(BuildContext context) {
    final globalState = ref.read(globalStateProvider);
    final auth = globalState.auth;
    final other = globalState.other;

    return auth.loggedIn 
    ?
    displayMode == "messages"
    ?
    SafeArea(
      child:messageList()
    )
    :
    Scaffold(
      body:FutureBuilder(
        future: _future,
        builder: (context, snapshot) {
          if(snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } 
          if (snapshot.hasError) {
            print(snapshot.error);
            return Center(child: Text("something went wrong"));
          }
          else{
            final result = snapshot.data as List<dynamic>;
            return SafeArea(
              child:_alphaList(
                result[0] as http.Response
              )
            );
          }
        },
      )
    ) 
    :
    Scaffold(
      body: SplashScreen(auth.loggedIn)
    );
  }
}
