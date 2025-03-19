table 63100 "NXT Dissect Order Header"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }

        field(2; "No. Series"; Code[10])
        {
            Caption = 'No. Series';
            DataClassification = CustomerContent;
        }


        field(3; "Sale Order No."; Code[20])
        {
            DataClassification = ToBeClassified;
            Caption = 'Sale Order No.';
            TableRelation = "Sales Header"."No." where("Document Type" = filter(Order));

            trigger OnValidate()
            var
                lRecSalesHeader: Record "Sales Header";
            begin


                If Rec."Sale Order No." <> xRec."Sale Order No." then begin

                    Clear("Sell-To Customer No.");
                    Clear("Sell-To Customer Name");
                    Clear("Due Date");
                    Clear("Starting Date");
                    Clear("Ending Date");


                    Clear(lRecSalesHeader);

                    lRecSalesHeader.Reset();
                    lRecSalesHeader.SetFilter("Document Type", '%1', lRecSalesHeader."Document Type"::Order);
                    lRecSalesHeader.SetFilter("No.", '%1', "Sale Order No.");
                    If lRecSalesHeader.Find('-') then begin
                        "Sell-To Customer No." := lRecSalesHeader."Sell-to Customer No.";
                        "Sell-To Customer Name" := lRecSalesHeader."Sell-to Customer Name";
                        "Due Date" := lRecSalesHeader."Shipment Date";
                        "Starting Date" := lRecSalesHeader."Shipment Date";
                        "Ending Date" := lRecSalesHeader."Shipment Date";
                    end;
                end;


            end;
        }


        field(4; "Sell-To Customer No."; Code[20])
        {
            DataClassification = ToBeClassified;
            Caption = 'Sell-To Customer No.';
            TableRelation = Customer;
            Editable = false;
        }
        field(5; "Sell-To Customer Name"; Text[100])
        {
            DataClassification = ToBeClassified;
            Caption = 'Sell-To Customer Name';
            Editable = false;
        }

        field(6; "Due Date"; Date)
        {
            DataClassification = ToBeClassified;
            Caption = 'Due Date';

            trigger OnValidate()
            var
                myInt: Integer;
            begin
                "Starting Date" := "Due Date";
                "Ending Date" := "Due Date";
            end;

        }

        field(7; "Starting Date"; Date)
        {
            DataClassification = ToBeClassified;
            Caption = 'Starting Date';

            trigger OnValidate()
            begin

                If "Ending Date" < "Starting Date" then
                    Error('Can not in put Starting Date!');

            end;

        }

        field(8; "Ending Date"; Date)
        {
            DataClassification = ToBeClassified;
            Caption = 'Ending Date';

            trigger OnValidate()
            begin

                If "Ending Date" < "Starting Date" then
                    Error('Can not in put Ending Date!');

            end;
        }

        field(9; "Item No."; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = Item;

        }

        field(10; "Description"; Code[100])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(11; "Description 2"; Code[50])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }

        field(12; "Location Code Output"; Code[10])
        {
            DataClassification = ToBeClassified;
            Caption = 'Location Code';
            TableRelation = Location;
        }

        field(13; "Posting Date"; Date)
        {
            DataClassification = ToBeClassified;
            Caption = 'Posting Date';
        }

        field(14; "Comment"; Text[100])
        {
            DataClassification = ToBeClassified;
            Caption = 'Comment';
        }

        field(15; "Status"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = "Open","Release","Cancel","Posted";
            Editable = false;
        }

        field(16; "Item Template Name"; Code[10])
        {
            Caption = 'Item Template Name';
            TableRelation = "Item Journal Template";
            Editable = false;
        }
        field(17; "Item Batch Name"; Code[10])
        {
            Caption = 'Item Batch Name';
            TableRelation = "Item Journal Batch".Name where("Journal Template Name" = field("Item Template Name"));
            Editable = false;
        }

        field(18; "Cal. Yield % & Cost"; Boolean)
        {
            Caption = 'Cal. Yield % & Cost';
            Editable = false;
        }

        field(19; "Gen. Bus. Posting Group"; Code[20])
        {
            Caption = 'Gen. Bus. Posting Group';
            TableRelation = "Gen. Business Posting Group";
        }

        //Customize BW.WW LEK Wannarat 21-10-2024 
        field(20; "User Create By"; Text[50])
        {
            Caption = 'Create By';
            Editable = false;
        }
        //Customize BW.WW LEK Wannarat 21-10-2024 
        field(21; "Sum Cost per Unit"; Decimal)
        {
            Editable = false;
        }
        field(22; "Location Code Consumption"; Code[10])
        {
            DataClassification = ToBeClassified;
            TableRelation = Location;
        }








        //------------------------------------------------------------------------------------------------------------
        field(1000; "Sum Cons. Qty."; Decimal)
        {
            CalcFormula = Sum("Item Journal Line".Quantity WHERE("Journal Template Name" = FIELD("Item Template Name"),
                                                                 "Journal Batch Name" = FIELD("Item Batch Name"),
                                                                 "Document No." = FIELD("No."),
                                                                 "Entry Type" = filter("Negative Adjmt.")));
            Caption = 'Sum Cons. Qty.';
            DecimalPlaces = 0 : 5;
            Editable = false;
            FieldClass = FlowField;
        }

        field(1001; "Sum Cons. Amt."; Decimal)
        {
            CalcFormula = Sum("Item Journal Line".Amount WHERE("Journal Template Name" = FIELD("Item Template Name"),
                                                                 "Journal Batch Name" = FIELD("Item Batch Name"),
                                                                 "Document No." = FIELD("No."),
                                                                 "Entry Type" = filter("Negative Adjmt.")));
            Caption = 'Sum Cons. Amt.';
            DecimalPlaces = 0 : 5;
            Editable = false;
            FieldClass = FlowField;
        }

        field(1003; "Sum Output Qty."; Decimal)
        {
            CalcFormula = Sum("Item Journal Line".Quantity WHERE("Journal Template Name" = FIELD("Item Template Name"),
                                                                 "Journal Batch Name" = FIELD("Item Batch Name"),
                                                                 "Document No." = FIELD("No."),
                                                                 "Entry Type" = filter("Positive Adjmt.")));
            Caption = 'Sum Output Qty.';
            DecimalPlaces = 0 : 5;
            Editable = false;
            FieldClass = FlowField;
        }

        field(1004; "Sum Output Amt."; Decimal)
        {
            CalcFormula = Sum("Item Journal Line".Amount WHERE("Journal Template Name" = FIELD("Item Template Name"),
                                                                 "Journal Batch Name" = FIELD("Item Batch Name"),
                                                                 "Document No." = FIELD("No."),
                                                                 "Entry Type" = filter("Positive Adjmt.")));
            Caption = 'Sum Output Amt.';
            DecimalPlaces = 0 : 5;
            Editable = false;
            FieldClass = FlowField;
        }
        field(1005; "Sum Output Yield %"; Decimal)
        {
            CalcFormula = Sum("Item Journal Line"."NXT Yield %" WHERE("Journal Template Name" = FIELD("Item Template Name"),
                                                                 "Journal Batch Name" = FIELD("Item Batch Name"),
                                                                 "Document No." = FIELD("No."),
                                                                 "Entry Type" = filter("Positive Adjmt.")));
            Caption = 'Sum Output Yield %';
            DecimalPlaces = 0 : 5;
            Editable = false;
            FieldClass = FlowField;
        }
        //------------------------------------------------------------------------------------------------------------






        //------------------------------------------------------------------------------------------------------------
        field(2000; "Sum Posted Cons. Qty."; Decimal)
        {
            CalcFormula = Sum("Item Ledger Entry".Quantity WHERE("BWK Gen. Bus. Posting Group" = FIELD("Gen. Bus. Posting Group"),
                                                                 "Document No." = FIELD("No."),
                                                                 "Entry Type" = filter("Negative Adjmt.")));
            Caption = 'Sum Posted Cons. Qty.';
            DecimalPlaces = 0 : 5;
            Editable = false;
            FieldClass = FlowField;
        }

        field(2001; "Sum Posted Cons. Amt."; Decimal)
        {
            CalcFormula = Sum("Value Entry"."Cost Amount (Actual)" WHERE("Gen. Bus. Posting Group" = FIELD("Gen. Bus. Posting Group"),
                                                                 "Document No." = FIELD("No."),
                                                                 "Item Ledger Entry Type" = filter("Negative Adjmt.")));
            Caption = 'Sum Posted Cons. Amt.';
            DecimalPlaces = 0 : 5;
            Editable = false;
            FieldClass = FlowField;
        }

        field(2003; "Sum Posted Output Qty."; Decimal)
        {
            CalcFormula = Sum("Item Ledger Entry".Quantity WHERE("BWK Gen. Bus. Posting Group" = FIELD("Gen. Bus. Posting Group"),
                                                                 "Document No." = FIELD("No."),
                                                                 "Entry Type" = filter("Positive Adjmt.")));
            Caption = 'Sum Posted Output Qty.';
            DecimalPlaces = 0 : 5;
            Editable = false;
            FieldClass = FlowField;
        }

        field(2004; "Sum Posted Output Amt."; Decimal)
        {
            CalcFormula = Sum("Value Entry"."Cost Amount (Actual)" WHERE("Gen. Bus. Posting Group" = FIELD("Gen. Bus. Posting Group"),
                                                                 "Document No." = FIELD("No."),
                                                                 "Item Ledger Entry Type" = filter("Positive Adjmt.")));
            Caption = 'Sum Posted Output Amt.';
            DecimalPlaces = 0 : 5;
            Editable = false;
            FieldClass = FlowField;
        }
        field(2005; "Sum Posted Output Yield %"; Decimal)
        {
            CalcFormula = Sum("Item Ledger Entry"."NXT Yield %" WHERE("BWK Gen. Bus. Posting Group" = FIELD("Gen. Bus. Posting Group"),
                                                                 "Document No." = FIELD("No."),
                                                                 "Entry Type" = filter("Positive Adjmt.")));
            Caption = 'Sum Posted Output Yield %';
            DecimalPlaces = 0 : 5;
            Editable = false;
            FieldClass = FlowField;
        }

        field(2006; "Sum Posted Diff. Amt."; Decimal)
        {
            CalcFormula = Sum("Value Entry"."Cost Amount (Actual)" WHERE("Gen. Bus. Posting Group" = FIELD("Gen. Bus. Posting Group"),
                                                                 "Document No." = FIELD("No.")));
            Caption = 'Sum Posted Diff. Amt.';
            DecimalPlaces = 0 : 5;
            Editable = false;
            FieldClass = FlowField;
        }

        //Customize By Mongkol.T for fASB2503-0074
        field(63102; "NXT Sum Cost Amount Act"; Decimal)
        {
            Caption = 'Sum Cost Amount Act';
            DecimalPlaces = 0 : 5;
            Editable = false;
            DataClassification = ToBeClassified;
        }
        field(63101; "NXT Count Revaluation"; Integer)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        //Customize By Mongkol.T for ASB2503-0074

    }

    keys
    {
        key(Key1; "No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;

    trigger OnInsert()
    var
        lRecInventorySetup: Record "Inventory Setup";
    begin
        "Posting Date" := WorkDate();
        "User Create By" := UserId;

        lRecInventorySetup.Get();
        lRecInventorySetup.TestField("NXT Item Template Name");
        lRecInventorySetup.TestField("NXT Item Batch Name");
        lRecInventorySetup.TestField("NXT Gen. Bus. Posting Group");

        Rec."Item Template Name" := lRecInventorySetup."NXT Item Template Name";
        Rec."Item Batch Name" := lRecInventorySetup."NXT Item Batch Name";
        Rec."Gen. Bus. Posting Group" := lRecInventorySetup."NXT Gen. Bus. Posting Group";

    end;



    trigger OnModify()
    begin

    end;

    trigger OnDelete()
    var
        lRecItemJournalLine: Record "Item Journal Line";
    begin
        lRecItemJournalLine.Reset();
        lRecItemJournalLine.SetFilter("Journal Template Name", '%1', Rec."Item Template Name");
        lRecItemJournalLine.SetFilter("Journal Batch Name", '%1', Rec."Item Batch Name");
        lRecItemJournalLine.SetFilter("Document No.", '%1', Rec."No.");
        if lRecItemJournalLine.FindFirst() then begin
            lRecItemJournalLine.DeleteAll(true);
        end;
    end;

    trigger OnRename()
    begin

    end;

    procedure "AssistEdit"(OldDissectOrderHeader: Record "NXT Dissect Order Header"): Boolean
    var
        lRecInventorySetup: Record "Inventory Setup";
        DissectOrderHeader: Record "NXT Dissect Order Header";
        DissectOrderHeader2: Record "NXT Dissect Order Header";
        NoSeries: Record "No. Series";
        NoSeriesCodeUnit: Codeunit "No. Series";
        text051: Label 'The document %1 already exists.';
    begin


        lRecInventorySetup.Get();
        lRecInventorySetup.TestField("NXT Dissect Order Series");


        DissectOrderHeader.COPY(Rec);

        if NoSeriesCodeUnit.LookupRelatedNoSeries(lRecInventorySetup."NXT Dissect Order Series", OldDissectOrderHeader."No. Series", DissectOrderHeader."No. Series") then begin
            DissectOrderHeader."No." := NoSeriesCodeUnit.GetNextNo(DissectOrderHeader."No. Series");

            IF DissectOrderHeader2.GET(DissectOrderHeader."No.") THEN
                ERROR(Text051, LOWERCASE(FORMAT(DissectOrderHeader."No.")));

            Rec := DissectOrderHeader;

            exit(true);
        end;


    end;



}