codeunit 60001 "NXT EventSubscriber"
{
    EventSubscriberInstance = StaticAutomatic; //ทุกครั้งที่ไป Std. ให้เข้า Event ของเราด้วย
    Permissions = tabledata "Item Ledger Entry" = rimd;

    trigger OnRun()
    var
        itemled: Record "Item Ledger Entry";
    begin
        itemled.Reset();
        itemled.SetFilter("Entry Type", '%1|%2', itemled."Entry Type"::"Assembly Consumption", itemled."Entry Type"::"Negative Adjmt.");
        itemled.SetFilter("NXT Production", '%1', true);
        if itemled.FindFirst() then begin
            itemled.ModifyAll("NXT Production", false);
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", 'OnAfterInitItemLedgEntry', '', false, false)]
    local procedure ItemJnlPostLineOnAfterInitItemLedgEntry(var NewItemLedgEntry: Record "Item Ledger Entry"; ItemJournalLine: Record "Item Journal Line")
    var
        lRecItem: Record Item;
        ReservationEnt: Record "Reservation Entry";
    begin
        NewItemLedgEntry."NXT Document Line No." := ItemJournalLine."Line No.";
        NewItemLedgEntry."NXT Yield %" := ItemJournalLine."NXT Yield %";

        NewItemLedgEntry."NXT Tab Document Line No." := ItemJournalLine."NXT Tab Document Line No.";
        NewItemLedgEntry."NXT Costing Method" := ItemJournalLine."NXT Costing Method";

        if lRecItem.get(ItemJournalLine."Item No.") then begin
            NewItemLedgEntry."NXT Base Unit of Measure" := lRecItem."Base Unit of Measure";
        end;

        NewItemLedgEntry."NXT Production" := ItemJournalLine."NXT Production";//Customize BW.WW LEK Wannarat 02-01-2025 ASB2411-0574

        ReservationEnt.Reset();
        ReservationEnt.SetRange("Item No.", ItemJournalLine."Item No.");
        ReservationEnt.SetRange("Lot No.", ItemJournalLine."Lot No.");
        ReservationEnt.SetRange("Location Code", ItemJournalLine."Location Code");
        if ReservationEnt.FindFirst() then begin
            NewItemLedgEntry."NXT Quantity KG" := ReservationEnt."NXT Quantity KG";
        end;

    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", 'OnAfterInsertItemLedgEntry', '', false, false)]
    local procedure ItemJnlPostLineOnAfterInsertItemLedgEntry(var ItemLedgerEntry: Record "Item Ledger Entry"; ItemJournalLine: Record "Item Journal Line"; var ItemLedgEntryNo: Integer; var ValueEntryNo: Integer; var ItemApplnEntryNo: Integer; GlobalValueEntry: Record "Value Entry"; TransferItem: Boolean; var InventoryPostingToGL: Codeunit "Inventory Posting To G/L"; var OldItemLedgerEntry: Record "Item Ledger Entry")
    var
        LRecReturnReceiptHeader: Record "Return Receipt Header";
        LRecReturnReceiptLine: Record "Return Receipt Line";
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        AssemblyHeader: Record "Assembly Header";
    begin
        //Customize BW.WW LEK Wannarat 19-12-2024 ASB2412-0015
        case ItemLedgerEntry."Document Type" of
            ItemLedgerEntry."Document Type"::"Sales Return Receipt":
                begin
                    If LRecReturnReceiptHeader.Get(ItemJournalLine."Document No.") then begin
                        SalesLine.Reset();
                        SalesLine.SetFilter("Document No.", '%1', LRecReturnReceiptHeader."Return Order No.");
                        SalesLine.SetFilter("Line No.", '%1', ItemJournalLine."Document Line No.");
                        if SalesLine.FindFirst() then begin
                            repeat
                                ItemLedgerEntry."NXT Return Case" := SalesLine."NXT Return Case";
                                ItemLedgerEntry.Modify(true);
                            until SalesLine.Next = 0;
                        end;
                    end;
                end;
            ItemLedgerEntry."Document Type"::"Posted Assembly":
                begin
                    if ItemLedgerEntry."Entry Type" = ItemLedgerEntry."Entry Type"::"Assembly Output" then begin
                        //Customize BW.WW LEK Wannarat 02-01-2025 ASB2411-0574
                        ItemLedgerEntry."NXT Production" := true;
                        ItemLedgerEntry.Modify(true);
                        //Customize BW.WW LEK Wannarat 02-01-2025 ASB2411-0574
                    end;
                end;
        end;
        //Customize BW.WW LEK Wannarat 19-12-2024 ASB2412-0015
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
    local procedure OnAfterCopyFromTransferHeaderReceipt(var TransferReceiptHeader: Record "Transfer Receipt Header"; TransferHeader: Record "Transfer Header")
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

    //Customize BW.Mongkol 06-01-2025 Onsite support Golive
    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnAftervalidateEvent', 'Search Name', false, false)]
    local procedure OnAftervalidateEvent_SearchName(var Rec: Record Customer; var xRec: Record Customer; CurrFieldNo: Integer)
    begin
        Rec."NXT_Search Name" := Rec."Search Name";
    end;
    //Customize BW.Mongkol 06-01-2025 Onsite support Golive

    //Customize BW.WW LEK Wannarat 19-12-2024 
    [EventSubscriber(ObjectType::Table, Database::"Assembly Header", 'OnAfterInitRecord', '', false, false)]
    local procedure OnAfterInitRecord(var AssemblyHeader: Record "Assembly Header")
    var
        txt: Text[20];
    begin
        // txt := AssemblyHeader.GetFilter("NXT Production Type");
        //AssemblyHeader.Validate("NXT Production Type");
        // Message(Format(AssemblyHeader.GetFilter("NXT Production Type")));

        case Format(AssemblyHeader.GetFilter("NXT Production Type")) of
            'Assembly':
                begin
                    AssemblyHeader."NXT Production Type" := AssemblyHeader."NXT Production Type"::Assembly;
                end;
            'Pork Cha-Shu':
                begin
                    AssemblyHeader."NXT Production Type" := AssemblyHeader."NXT Production Type"::"Pork Cha-Shu";
                end;
            'Sauce and Soup':
                begin
                    AssemblyHeader."NXT Production Type" := AssemblyHeader."NXT Production Type"::"Sauce and Soup";
                end;
            'Tumbling':
                begin
                    AssemblyHeader."NXT Production Type" := AssemblyHeader."NXT Production Type"::Tumbling;
                end
            else begin
                AssemblyHeader."NXT Production Type" := AssemblyHeader."NXT Production Type"::Assembly;
            end;
        end;
    end;
    //Customize BW.WW LEK Wannarat 19-12-2024 

    // Customize Mongkol.T for Hide dialog ---------------------
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post", 'OnBeforeCode', '', false, false)]
    local procedure OnBeforeCode(var ItemJournalLine: Record "Item Journal Line"; var HideDialog: Boolean; var SuppressCommit: Boolean; var IsHandled: Boolean)
    begin
        if (ItemJournalLine."Journal Template Name" = 'REVALUATIO') and (ItemJournalLine."Journal Batch Name" = 'AUTO') then
            HideDialog := true;
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Batch", 'OnBeforeOpenProgressDialog', '', false, false)]
    local procedure OnBeforeOpenProgressDialog(var ItemJnlLine: Record "Item Journal Line"; var Window: Dialog; var WindowIsOpen: Boolean; var IsHandled: Boolean)
    begin
        if (ItemJnlLine."Journal Template Name" = 'REVALUATIO') and (ItemJnlLine."Journal Batch Name" = 'AUTO') then
            IsHandled := true;
    end;
    // Customize Mongkol.T for Hide dialog ---------------------


    // Customize Mongkol.T for WCB2503-0321 -------------------------
    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", 'OnAfterUpdateDirectUnitCost', '', false, false)]
    local procedure OnAfterUpdateDirectUnitCost(var PurchLine: Record "Purchase Line"; xPurchLine: Record "Purchase Line"; CalledByFieldNo: Integer; CurrFieldNo: Integer)
    begin
        if PurchLine."NXT Line Amount" <> 0 then begin
            if PurchLine."Direct Unit Cost" <> xPurchLine."Direct Unit Cost" then
                PurchLine.Validate("Direct Unit Cost", xPurchLine."Direct Unit Cost");
        end;
    end;
    // ---------------------------------------------------------------
}