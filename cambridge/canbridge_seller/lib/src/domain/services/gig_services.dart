abstract class GigServices {
  Future getGigs();

  Future createGigs({required dynamic body});
  Future updateGigs({required String id,required dynamic body});
  Future getGigCategories();
}
