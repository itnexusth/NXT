//Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0020
page 62000 "NXT Sales Order Shipment"
{
    ApplicationArea = Basic, Suite;
    LinksAllowed = false;
    PageType = List;
    SourceTable = "Sales Line";
    // SourceTableView = sorting("No.") where("Completely Shipped" = filter(false), "Outstanding Quantity" = filter(<> 0), "Document Type" = filter(Order), "NXT Status" = const(Released),
    //                                     "NXT Update Qty to Ship" = const(false));

    SourceTableView = sorting("No.");
    UsageCategory = Lists;
    InsertAllowed = false;
    DeleteAllowed = false;
    RefreshOnActivate = true;

    layout
    {
        area(content)
        {
            repeater(Control1)
            {
                ShowCaption = false;
                //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0020
                field("Document Type"; Rec."Document Type")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies the type of document that you are about to create.';
                    Editable = false;
                }
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies the document number.';
                    Editable = false;
                }
                field("Sell-to Customer No."; Rec."Sell-to Customer No.")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies the number of the customer.';
                    Editable = false;
                }
                field("NXT Sell-to Customer Name"; Rec."NXT Sell-to Customer Name")
                {
                    ApplicationArea = all;
                    Editable = false;
                }
                field("NXT_Ship to Name"; Rec."NXT_Ship to Name")
                {
                    ApplicationArea = all;
                    Editable = false;
                }
                field(Type; Rec.Type)
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies the type of entity that will be posted for this sales line, such as Item, Resource, or G/L Account. The type that you enter in this field determines what you can select in the No. field.';
                    Editable = false;
                }
                field("No."; Rec."No.")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies the number of the involved entry or record, according to the specified number series.';
                    Editable = false;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies a description of the entry of the product to be sold. To add a non-transactional text line, fill in the Description field only.';
                    Editable = false;
                }
                field("Description 2"; Rec."Description 2")
                {
                    ApplicationArea = Basic, Suite;
                    Importance = Additional;
                    ToolTip = 'Specifies information in addition to the description.';
                    Editable = false;
                }
                field("Price description"; Rec."Price description")
                {
                    ApplicationArea = All;
                }

                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = Location;
                    ToolTip = 'Specifies the inventory location from which the items sold should be picked and where the inventory decrease is registered.';
                    Editable = false;
                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies how many units are being sold.';
                    Editable = false;
                }
                field("Qty. to Ship"; Rec."Qty. to Ship")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies the quantity of items that remain to be shipped.';
                    Editable = true;
                    Style = Ambiguous;

                    trigger OnValidate()
                    var
                        HHLine: Record "BWK HH Transaction Line";
                        HHLot: Record "BWK HH Transaction Line Lot";
                    begin
                        //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0020
                        if Rec."Qty. to Ship" > 0 then begin
                            Rec."NXT Update Qty to Ship" := true;
                            Rec."BWK Flag Update Handheld" := true;
                            Rec."NXT User Update Qty. to Ship" := UserId;
                            Rec.Modify;
                        end else begin
                            Rec."NXT Update Qty to Ship" := false;
                            Rec."BWK Flag Update Handheld" := false;
                            Rec."NXT User Update Qty. to Ship" := '';
                            Rec.Modify;
                        end;
                        //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0020
                    end;
                }
                field("Unit of Measure Code"; Rec."Unit of Measure Code")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies how each unit of the item or resource is measured, such as in pieces or hours. By default, the value in the Base Unit of Measure field on the item or resource card is inserted.';
                    Editable = false;
                }
                field("Shipment Date"; Rec."Shipment Date")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies when items on the document are shipped or were shipped. A shipment date is usually calculated from a requested delivery date plus lead time.';
                    Editable = false;
                }
                field("Outstanding Quantity"; Rec."Outstanding Quantity")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies how many units on the order line have not yet been shipped.';
                    Editable = false;
                }
                field("NXT Update Qty to Ship"; Rec."NXT Update Qty to Ship")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("NXT User Update Qty. to Ship"; Rec."NXT User Update Qty. to Ship")
                {
                    ApplicationArea = all;
                }
                //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0020
            }
        }
    }

    actions
    {
        area(navigation)
        {
            group("&Line")
            {
                Caption = '&Line';
                Image = Line;
                action("Show Document")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Show Document';
                    Image = View;
                    ShortCutKey = 'Shift+F7';
                    ToolTip = 'Open the document that the selected line exists on.';

                    trigger OnAction()
                    var
                        PageManagement: Codeunit "Page Management";
                    begin
                        SalesHeader.Get(Rec."Document Type", Rec."Document No.");
                        PageManagement.PageRun(SalesHeader);
                    end;
                }
                action("Reservation Entries")
                {
                    AccessByPermission = TableData Item = R;
                    ApplicationArea = Reservation;
                    Caption = 'Reservation Entries';
                    Image = ReservationLedger;
                    ToolTip = 'View the entries for every reservation that is made, either manually or automatically.';

                    trigger OnAction()
                    begin
                        Rec.ShowReservationEntries(true);
                    end;
                }
                action("Item &Tracking Lines")
                {
                    ApplicationArea = ItemTracking;
                    Caption = 'Item &Tracking Lines';
                    Image = ItemTrackingLines;
                    ShortCutKey = 'Ctrl+Alt+I';
                    ToolTip = 'View or edit serial, lot and package numbers that are assigned to the item on the document or journal line.';

                    trigger OnAction()
                    begin
                        Rec.OpenItemTrackingLines();
                    end;
                }
                action("Detach Lines")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Detach Lines';
                    Image = CancelAllLines;
                    Visible = DetachLinesVisible;
                    ToolTip = 'Detach the selected non-inventory product lines from the inventory item line.';

                    trigger OnAction()
                    var
                        SalesLine: Record "Sales Line";
                    begin
                        CurrPage.SetSelectionFilter(SalesLine);
                        SalesLine.ModifyAll("Attached to Line No.", 0);
                    end;
                }
                action(RedistributeAccAllocations)
                {
                    ApplicationArea = All;
                    Caption = 'Redistribute Account Allocations';
                    Image = EditList;
#pragma warning disable AA0219
                    ToolTip = 'Use this action to redistribute the account allocations for this line.';
#pragma warning restore AA0219

                    trigger OnAction()
                    var
                        AllocAccManualOverride: Page "Redistribute Acc. Allocations";
                    begin
                        if ((Rec."Type" <> Rec."Type"::"Allocation Account") and (Rec."Selected Alloc. Account No." = '')) then
                            Error(ActionOnlyAllowedForAllocationAccountsErr);

                        AllocAccManualOverride.SetParentSystemId(Rec.SystemId);
                        AllocAccManualOverride.SetParentTableId(Database::"Sales Line");
                        AllocAccManualOverride.RunModal();
                    end;
                }
                action(ReplaceAllocationAccountWithLines)
                {
                    ApplicationArea = All;
                    Caption = 'Generate lines from Allocation Account Line';
                    Image = CreateLinesFromJob;
#pragma warning disable AA0219
                    ToolTip = 'Use this action to replace the Allocation Account line with the actual lines that would be generated from the line itself.';
#pragma warning restore AA0219

                    trigger OnAction()
                    var
                        SalesAllocAccMgt: Codeunit "Sales Alloc. Acc. Mgt.";
                    begin
                        if ((Rec."Type" <> Rec."Type"::"Allocation Account") and (Rec."Selected Alloc. Account No." = '')) then
                            Error(ActionOnlyAllowedForAllocationAccountsErr);

                        SalesAllocAccMgt.CreateLinesFromAllocationAccountLine(Rec);
                        Rec.Delete();
                        CurrPage.Update(false);
                    end;
                }
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process', Comment = 'Generated from the PromotedActionCategories property index 1.';

                actionref("Show Document_Promoted"; "Show Document")
                {
                }
                actionref("Item &Tracking Lines_Promoted"; "Item &Tracking Lines")
                {
                }
                actionref("Reservation Entries_Promoted"; "Reservation Entries")
                {
                }
                actionref("Detach Lines_Promoted"; "Detach Lines")
                {
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Rec.ShowShortcutDimCode(ShortcutDimCode);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Clear(ShortcutDimCode);
    end;

    trigger OnOpenPage()
    var
        AllocationAccountMgt: Codeunit "Allocation Account Mgt.";
        SalesLines: Record "Sales Line";
        LCustomer: Record Customer;
    begin
        UseAllocationAccountNumber := AllocationAccountMgt.UseAllocationAccountNoField();
        DetachLinesVisible := Rec.GetFilter("Attached to Line No.") <> '';

        //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0020
        //Customize BW.WW LEK Wannarat 07-01-2025
        SalesLines.Copy(Rec);
        SalesLines.Reset();
        SalesLines.SetFilter("Document Type", '%1', SalesLines."Document Type"::Order);
        SalesLines.SetFilter("Outstanding Quantity", '<>%1', 0);
        SalesLines.SetFilter("Completely Shipped", '%1', false);
        SalesLines.SetFilter("NXT Update Qty to Ship", '%1', false);
        if SalesLines.FindFirst() then begin
            LCustomer.Reset();
            LCustomer.SetFilter("No.", '%1', Rec."Sell-to Customer No.");
            if LCustomer.FindFirst() then begin
                SalesLines."NXT Sell-to Customer Name" := LCustomer.Name;
            end;
            SalesLines.ModifyAll("Qty. to Ship", 0);
            SalesLines.ModifyAll("NXT Update Qty to Ship", false);
            SalesLines.ModifyAll("NXT User Update Qty. to Ship", '');
        end;

        SalesLines.Copy(Rec);
        SalesLines.Reset();
        SalesLines.SetFilter("Document Type", '%1', SalesLines."Document Type"::Order);
        SalesLines.SetFilter("Outstanding Quantity", '<>%1', 0);
        SalesLines.SetFilter("Completely Shipped", '%1', false);
        SalesLines.SetFilter("NXT Sell-to Customer Name", '%1', '');
        if SalesLines.FindFirst() then begin
            repeat
                LCustomer.Reset();
                LCustomer.SetFilter("No.", '%1', SalesLines."Sell-to Customer No.");
                if LCustomer.FindFirst() then begin
                    SalesLines."NXT Sell-to Customer Name" := LCustomer.Name;
                    SalesLines.Modify;
                end;
            until SalesLines.Next = 0;
        end;
        //Customize BW.WW LEK Wannarat 07-01-2025

        //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0020

        //Customize By Mongkol.T WCB2502-0038 -------------------------------------
        Rec.SetFilter("Completely Shipped", '%1', false);
        Rec.SetFilter("Outstanding Quantity", '<>%1', 0);
        Rec.SetFilter("Document Type", '%1', Rec."Document Type"::Order);
        Rec.SetFilter("NXT Status", '%1', Rec."NXT Status"::Released);
        Rec.SetFilter("NXT Update Qty to Ship", '%1', false);
        //Customize By Mongkol.T WCB2502-0038 -------------------------------------
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        RecSalesLine: Record "Sales Line";
        Handheld: Record "BWK HH Transaction Line";
        HandheldLot: Record "BWK HH Transaction Line Lot";
        Reservation: Record "Reservation Entry";
        ReservationSum: Record "Reservation Entry";
    begin
        //Customize BW.WW LEK Wannarat 19-12-2024 
        RecSalesLine.Reset();
        RecSalesLine.SetFilter("Document Type", '%1', RecSalesLine."Document Type"::Order);
        RecSalesLine.SetFilter("BWK Flag Update Handheld", '%1', true);
        if RecSalesLine.FindFirst() then begin
            repeat
                Handheld.Reset();
                Handheld.SetFilter("BWK Document Type", '%1', Handheld."BWK Document Type"::"Sales Shipment");
                Handheld.SetFilter("BWK Ref. Order No.", '%1', RecSalesLine."Document No.");
                Handheld.SetFilter("BWK Ref. Order Line No.", '%1', RecSalesLine."Line No.");
                if Handheld.FindFirst() then begin
                    HandheldLot.Reset();
                    HandheldLot.SetFilter("BWK Document Type", '%1', Handheld."BWK Document Type");
                    HandheldLot.SetFilter("BWK Document No.", '%1', Handheld."BWK Document No.");
                    HandheldLot.SetFilter("BWK Line No.", '%1', Handheld."BWK Line No.");
                    if HandheldLot.FindFirst() then begin
                        HandheldLot.DeleteAll(true);
                    end;
                    Handheld.Validate("BWK Quantity", RecSalesLine."Qty. to Ship");

                    Reservation.Reset();
                    Reservation.SetFilter("Source Type", '%1', 37);
                    Reservation.SetFilter("Source Subtype", '%1', 1);
                    Reservation.SetFilter("Source ID", '%1', RecSalesLine."Document No.");
                    Reservation.SetFilter("Source Ref. No.", '%1', RecSalesLine."Line No.");
                    if Reservation.FindFirst() then begin
                        repeat
                            HandheldLot.Init();
                            HandheldLot.Validate("BWK Document Type", Handheld."BWK Document Type");
                            HandheldLot.Validate("BWK Document No.", Handheld."BWK Document No.");
                            HandheldLot.Validate("BWK Line No.", Handheld."BWK Line No.");
                            HandheldLot.Validate("BWK Item No.", Handheld."BWK Item No.");
                            HandheldLot.Validate("BWK Quantity", Abs(Reservation.Quantity));
                            HandheldLot.Validate("BWK Location Code", Handheld."BWK Location Code");

                            if Reservation."Lot No." <> '' then
                                HandheldLot.Validate("BWK Lot No.", Reservation."Lot No.");
                            if Reservation."Serial No." <> '' then
                                HandheldLot.Validate("BWK Serial No.", Reservation."Serial No.");
                            if Reservation."Expiration Date" <> 0D then
                                HandheldLot.Validate("BWK Expire Date", Reservation."Expiration Date");

                            HandheldLot.Insert(true);
                        until Reservation.Next = 0;
                    end;

                    ReservationSum.Reset();
                    ReservationSum.SetFilter("Source Type", '%1', 37);
                    ReservationSum.SetFilter("Source Subtype", '%1', 1);
                    ReservationSum.SetFilter("Source ID", '%1', RecSalesLine."Document No.");
                    ReservationSum.SetFilter("Source Ref. No.", '%1', RecSalesLine."Line No.");
                    if ReservationSum.FindFirst() then begin
                        ReservationSum.CalcSums(Quantity);
                        Handheld.Validate("BWK Qty. Confirm", Abs(ReservationSum.Quantity));
                    end else
                        Handheld.Validate("BWK Qty. Confirm", RecSalesLine."Qty. to Ship");
                    Handheld.Modify(true);
                end;

                RecSalesLine."BWK Flag Update Handheld" := false;
                RecSalesLine.Modify;
            until RecSalesLine.Next = 0;
        end;
        //Customize BW.WW LEK Wannarat 19-12-2024 
    end;

    var
        SalesHeader: Record "Sales Header";
        DetachLinesVisible: Boolean;
        UseAllocationAccountNumber: Boolean;
        ActionOnlyAllowedForAllocationAccountsErr: Label 'This action is only available for lines that have Allocation Account set as Type.';

    protected var
        ShortcutDimCode: array[8] of Code[20];
}
//Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0020