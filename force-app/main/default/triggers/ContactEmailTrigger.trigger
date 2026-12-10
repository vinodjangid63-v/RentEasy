trigger ContactEmailTrigger on Contact (before update) {
    if (Trigger.isBefore && Trigger.isUpdate) {
        ContactHendlerTrigger.department(Trigger.new);
    }
}
