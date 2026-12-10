@IsTest
private class LateFeeSchedulerTest {

    @IsTest
    static void testScheduler() {

        Test.startTest();

        String jobId = System.schedule(
            'Late Fee Test Job',
            '0 0 1 * * ?',
            new LateFeeScheduler()
        );

        Test.stopTest();

        System.assertNotEquals(null, jobId);
    }
}