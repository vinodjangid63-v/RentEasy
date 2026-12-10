public class LateFeeScheduler implements Schedulable {

    public void execute(SchedulableContext sc) {

        Database.executeBatch(
            new LateFeeBatch(),
            200
        );

    }
}