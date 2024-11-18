codeunit 60001 "NXT EventSubscriber"
{

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", 'OnAfterInitItemLedgEntry', '', false, false)]
    local procedure ItemJnlPostLineOnAfterInitItemLedgEntry(var NewItemLedgEntry: Record "Item Ledger Entry"; ItemJournalLine: Record "Item Journal Line")
    var
        lRecItem: Record Item;
    begin
        NewItemLedgEntry."NXT Document Line No." := ItemJournalLine."Line No.";
        NewItemLedgEntry."NXT Yield %" := ItemJournalLine."NXT Yield %";

        NewItemLedgEntry."NXT Tab Document Line No." := ItemJournalLine."NXT Tab Document Line No.";
        NewItemLedgEntry."NXT Costing Method" := ItemJournalLine."NXT Costing Method";
        
        if lRecItem.get(ItemJournalLine."Item No.") then begin
            NewItemLedgEntry."NXT Base Unit of Measure" := lRecItem."Base Unit of Measure";
        end;

    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TransferOrder-Post Transfer", 'OnInsertDirectTransHeaderOnBeforeDirectTransHeaderInsert', '', false, false)]
    local procedure OnInsertDirectTransHeaderOnBeforeDirectTransHeaderInsert(var DirectTransHeader: Record "Direct Trans. Header"; TransferHeader: Record "Transfer Header")
    begin
        DirectTransHeader."NXT Branch Code" := TransferHeader."NXT Branch Code";
        DirectTransHeader."NXT Customer Address" := TransferHeader."NXT Customer Address";
        DirectTransHeader."NXT Customer Address 2" := TransferHeader."NXT Customer Address 2";
        DirectTransHeader."NXT Customer City" := TransferHeader."NXT Customer City";
        DirectTransHeader."NXT Customer Name" := TransferHeader."NXT Customer Name";
        DirectTransHeader."NXT Customer Post Code" := TransferHeader."NXT Customer Post Code";
        DirectTransHeader."NXT Head Office" := TransferHeader."NXT Head Office";
        DirectTransHeader."NXT Transfer to Customer No." := TransferHeader."NXT Transfer to Customer No.";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transfer Shipment Header", 'OnAfterCopyFromTransferHeader', '', false, false)]
    local procedure OnAfterCopyFromTransferHeader(var TransferShipmentHeader: Record "Transfer Shipment Header"; TransferHeader: Record "Transfer Header")
    begin
        TransferShipmentHeader."NXT Branch Code" := TransferHeader."NXT Branch Code";
        TransferShipmentHeader."NXT Customer Address" := TransferHeader."NXT Customer Address";
        TransferShipmentHeader."NXT Customer Address 2" := TransferHeader."NXT Customer Address 2";
        TransferShipmentHeader."NXT Customer City" := TransferHeader."NXT Customer City";
        TransferShipmentHeader."NXT Customer Name" := TransferHeader."NXT Customer Name";
        TransferShipmentHeader."NXT Customer Post Code" := TransferHeader."NXT Customer Post Code";
        TransferShipmentHeader."NXT Head Office" := TransferHeader."NXT Head Office";
        TransferShipmentHeader."NXT Transfer to Customer No." := TransferHeader."NXT Transfer to Customer No.";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transfer Receipt Header", 'OnAfterCopyFromTransferHeader', '', false, false)]
    local procedure MyProcedure(var TransferReceiptHeader: Record "Transfer Receipt Header"; TransferHeader: Record "Transfer Header")
    begin
        TransferReceiptHeader."NXT Branch Code" := TransferHeader."NXT Branch Code";
        TransferReceiptHeader."NXT Customer Address" := TransferHeader."NXT Customer Address";
        TransferReceiptHeader."NXT Customer Address 2" := TransferHeader."NXT Customer Address 2";
        TransferReceiptHeader."NXT Customer City" := TransferHeader."NXT Customer City";
        TransferReceiptHeader."NXT Customer Name" := TransferHeader."NXT Customer Name";
        TransferReceiptHeader."NXT Customer Post Code" := TransferHeader."NXT Customer Post Code";
        TransferReceiptHeader."NXT Head Office" := TransferHeader."NXT Head Office";
        TransferReceiptHeader."NXT Transfer to Customer No." := TransferHeader."NXT Transfer to Customer No.";
    end;
}