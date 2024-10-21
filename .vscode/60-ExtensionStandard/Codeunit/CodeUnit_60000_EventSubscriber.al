codeunit 60001 "NXT EventSubscriber"
{

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", 'OnAfterInitItemLedgEntry', '', false, false)]
    local procedure ItemJnlPostLineOnAfterInitItemLedgEntry(var NewItemLedgEntry: Record "Item Ledger Entry"; ItemJournalLine: Record "Item Journal Line")
    var
        lRecItem: Record Item;
    begin
        NewItemLedgEntry."NXT Document Line No." := ItemJournalLine."Line No.";
        NewItemLedgEntry."NXT Yield %" := ItemJournalLine."NXT Yield %";

        if lRecItem.get(ItemJournalLine."Item No.") then begin
            NewItemLedgEntry."NXT Base Unit of Measure" := lRecItem."Base Unit of Measure";
        end;

    end;

}