public class ContactHendlerTrigger {
    public Static void department(List<Contact> conList){
        for(Contact con : conList) {
            if(con.Department == null){
                con.Department = 'General';
            }
        }
    }
}