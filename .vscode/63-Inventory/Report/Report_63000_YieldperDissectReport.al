//Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297
report 63000 "NXT Yield% Dissect Report"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = '.\.vscode\63-Inventory\ReportDesigner\Report_63000_YieldDissectReport.rdl';


    dataset
    {
        dataitem("NXT Dissect Order Header"; "NXT Dissect Order Header")
        {
            RequestFilterFields = Status;
            column(No_OutHead; "No.") { }
            column(Item_No_OutHead; "Item No.") { }
            column(Description_OutHead; Description) { }
            column(Sum_Output_Qty_OutHead; "Sum Output Qty.") { }
            column(Posting_Date_OutHead; Format("Posting Date", 0, '<Day,2>/<Month,2>/<Year,4>')) { }
            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(USERID; _USERID) { }
            column(ShowReportFilter; ShowReportFilter) { }
            column(Sum_Cost_per_Unit; ProductCostperUnit) { }

            dataitem(LineOutPut; "Item Journal Line")
            {
                UseTemporary = true;
                DataItemTableView = sorting("Journal Template Name", "Journal Batch Name", "Document No.", "Line No.") where("Entry Type" = filter("Entry Type"::"Positive Adjmt."));
                DataItemLink = "Journal Template Name" = field("Item Template Name"), "Journal Batch Name" = field("Item Batch Name"), "Document No." = field("No.");

                column(Document_No_OutputLine; "Document No.") { }
                column(Item_No_QutputLine; "Item No.") { }
                column(Description_QutputLine; Description) { }
                column(Location_QutputLine; "Location Code") { }
                column(Quantity_QutputLine; Quantity) { }
                column(UOM_QutputLine; "Unit of Measure Code") { }
                column(Bin_QutputLine; "Bin Code") { }
                column(NXT_Yield_QutputLine; "NXT Yield %") { }
                column(Unit_Cost_QutputLine; "Unit Cost") { }
                column(Amount_QutputLine; Amount) { }
                column(fixcostfortiprooteperUnit_12; fixcostfortiprooteperUnit) { }
                column(FixCosttiprooteTotal_13; FixCosttiprooteTotal) { }
                column(CostforTongueBodyTotal_14; CostforTongueBodyTotal) { }
                column(CostforTongueBodyperUnit_15; CostforTongueBodyperUnit) { }

                dataitem(LineConsumption; "Item Journal Line")
                {
                    UseTemporary = true;
                    DataItemTableView = sorting("Journal Template Name", "Journal Batch Name", "Document No.", "Line No.") where("Entry Type" = filter("Entry Type"::"Negative Adjmt."));
                    DataItemLink = "Journal Template Name" = field("Journal Template Name"), "Journal Batch Name" = field("Journal Batch Name"), "Document No." = field("Document No."),
                    "NXT Tab Document Line No." = field("NXT Tab Document Line No.");

                    column(Document_No_ConsumpLine; "Document No.") { }
                    column(Item_No_ConsumpLine; "Item No.") { }
                    column(Description_ConsumpLine; Description) { }
                    column(Location_ConsumpLine; "Location Code") { }
                    column(Quantity_ConsumpLine; Quantity) { }
                    column(UOM_ConsumpLine; "Unit of Measure Code") { }
                    column(Bin_ConsumpLine; "Bin Code") { }
                    column(Unit_Cost_ConsumpLine; "Unit Cost") { }
                    column(Amount_ConsumpLine; Amount) { }
                }
                trigger OnAfterGetRecord()
                var
                    LItem: Record Item;
                begin
                    LItem.Reset();
                    LItem.SetFilter("No.", '%1', LineOutPut."Item No.");
                    LItem.SetFilter("Costing Method", '%1', LItem."Costing Method"::Standard);
                    if LItem.FindFirst() then begin
                        fixcostfortiprooteperUnit := LItem."Standard Cost"; //12
                        FixCosttiprooteTotal := LineOutPut.Amount; //13
                        CostforTongueBodyTotal := 0; //14
                        CostforTongueBodyperUnit := 0; //15
                    end else begin
                        fixcostfortiprooteperUnit := 0;//12
                        FixCosttiprooteTotal := 0;//13
                        CostforTongueBodyTotal := LineOutPut.Amount; //14
                        CostforTongueBodyperUnit := LineOutPut."Unit Cost";//15
                    end;
                end;
            }


            trigger OnAfterGetRecord()
            var
                LDocNo: Text;
                countComment: Integer;
                DocLineNo: integer;
            begin
                FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);

                if "NXT Dissect Order Header"."Sum Cost per Unit" = 0 then begin
                    "NXT Dissect Order Header".CalcFields("Sum Cons. Amt.", "Sum Output Qty.");
                    if "NXT Dissect Order Header"."Sum Output Qty." <> 0 then
                        ProductCostperUnit := round("NXT Dissect Order Header"."Sum Cons. Amt." / "NXT Dissect Order Header"."Sum Output Qty.", 0.01);
                end else
                    ProductCostperUnit := "NXT Dissect Order Header"."Sum Cost per Unit";

                ItemJournalLineOut.Reset();
                ItemJournalLineOut.SetFilter("Journal Template Name", '%1', "NXT Dissect Order Header"."Item Template Name");
                ItemJournalLineOut.SetFilter("Journal Batch Name", '%1', "NXT Dissect Order Header"."Item Batch Name");
                ItemJournalLineOut.SetFilter("Document No.", '%1', "NXT Dissect Order Header"."No.");
                ItemJournalLineOut.SetFilter("Entry Type", '%1', ItemJournalLineOut."Entry Type"::"Positive Adjmt.");
                if ItemJournalLineOut.FindFirst() then begin
                    repeat
                        LineOutPut.Init();
                        LineOutPut.TransferFields(ItemJournalLineOut);
                        LineNo += 10000;
                        LineOutPut."Line No." := LineNo;
                        LineOutPut."NXT Tab Document Line No." := GetLastDocLineno("NXT Dissect Order Header"."Item Template Name", "NXT Dissect Order Header"."Item Batch Name", "NXT Dissect Order Header"."No.", true);
                        LineOutPut.Insert();
                    until ItemJournalLineOut.Next = 0;
                end else begin
                    ItemLedgerEntry.Reset();
                    ItemLedgerEntry.SetFilter("Document No.", '%1', "NXT Dissect Order Header"."No.");
                    ItemLedgerEntry.SetFilter("Entry Type", '%1', ItemLedgerEntry."Entry Type"::"Positive Adjmt.");
                    if ItemLedgerEntry.FindFirst() then begin
                        repeat
                            LineNo += 10000;
                            LineOutPut.Init();
                            LineOutPut."Journal Template Name" := "NXT Dissect Order Header"."Item Template Name";
                            LineOutPut."Journal Batch Name" := "NXT Dissect Order Header"."Item Batch Name";
                            LineOutPut."Line No." := LineNo;
                            LineOutPut."NXT Tab Document Line No." := GetLastDocLineno("NXT Dissect Order Header"."Item Template Name", "NXT Dissect Order Header"."Item Batch Name", "NXT Dissect Order Header"."No.", true);
                            LineOutPut.Insert(true);

                            LineOutPut.Validate("Entry Type", LineOutPut."Entry Type"::"Positive Adjmt.");
                            LineOutPut.Validate("Document No.", "NXT Dissect Order Header"."No.");
                            LineOutPut.Validate("Posting Date", "NXT Dissect Order Header"."Posting Date");
                            LineOutPut.Validate("Gen. Bus. Posting Group", "NXT Dissect Order Header"."Gen. Bus. Posting Group");
                            LineOutPut.Validate("Item No.", ItemLedgerEntry."Item No.");
                            LineOutPut.Validate("Location Code", ItemLedgerEntry."Location Code");
                            LineOutPut.Validate("Bin Code", ItemLedgerEntry."BWK Bin Code");
                            LineOutPut.Validate(Quantity, Abs(ItemLedgerEntry.Quantity));
                            LineOutPut.Validate("Unit of Measure Code", ItemLedgerEntry."Unit of Measure Code");
                            ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                            LineOutPut.Validate(Amount, ItemLedgerEntry."Cost Amount (Actual)");
                            LineOutPut.Validate("Unit Cost", Round(ItemLedgerEntry."Cost Amount (Actual)" / ItemLedgerEntry.Quantity, 0.01));
                            LineOutPut.Validate("NXT Yield %", ItemLedgerEntry."NXT Yield %");
                            LineOutPut.Validate("NXT Tab Document Line No.", ItemLedgerEntry."NXT Tab Document Line No.");
                            LineOutPut.Validate("NXT Base Unit of Measure", ItemLedgerEntry."NXT Base Unit of Measure");
                            LineOutPut.Validate("NXT Costing Method", ItemLedgerEntry."NXT Costing Method");
                            LineOutPut.Modify(true);
                        until ItemLedgerEntry.Next = 0;
                    end;
                end;

                ItemJournalLineConsump.Reset();
                ItemJournalLineConsump.SetFilter("Journal Template Name", '%1', "NXT Dissect Order Header"."Item Template Name");
                ItemJournalLineConsump.SetFilter("Journal Batch Name", '%1', "NXT Dissect Order Header"."Item Batch Name");
                ItemJournalLineConsump.SetFilter("Document No.", '%1', "NXT Dissect Order Header"."No.");
                ItemJournalLineConsump.SetFilter("Entry Type", '%1', ItemJournalLineConsump."Entry Type"::"Negative Adjmt.");
                if ItemJournalLineConsump.FindFirst() then begin
                    repeat
                        LineConsumption.Init();
                        LineConsumption.TransferFields(ItemJournalLineConsump);
                        LineNo += 10000;
                        LineConsumption."Line No." := LineNo;
                        LineConsumption."NXT Tab Document Line No." := GetLastDocLineno("NXT Dissect Order Header"."Item Template Name", "NXT Dissect Order Header"."Item Batch Name", "NXT Dissect Order Header"."No.", false);
                        LineConsumption.Insert();
                    until ItemJournalLineOut.Next = 0;
                end else begin
                    ItemLedgerEntry.Reset();
                    ItemLedgerEntry.SetFilter("Document No.", '%1', "NXT Dissect Order Header"."No.");
                    ItemLedgerEntry.SetFilter("Entry Type", '%1', ItemLedgerEntry."Entry Type"::"Negative Adjmt.");
                    if ItemLedgerEntry.FindFirst() then begin
                        repeat
                            LineNo += 10000;
                            LineConsumption.Init();
                            LineConsumption."Journal Template Name" := "NXT Dissect Order Header"."Item Template Name";
                            LineConsumption."Journal Batch Name" := "NXT Dissect Order Header"."Item Batch Name";
                            LineConsumption."Line No." := LineNo;
                            LineConsumption."NXT Tab Document Line No." := GetLastDocLineno("NXT Dissect Order Header"."Item Template Name", "NXT Dissect Order Header"."Item Batch Name", "NXT Dissect Order Header"."No.", false);
                            LineConsumption.Insert(true);

                            LineConsumption.Validate("Document No.", "NXT Dissect Order Header"."No.");
                            LineConsumption.Validate("Posting Date", "NXT Dissect Order Header"."Posting Date");
                            LineConsumption.Validate("Entry Type", LineConsumption."Entry Type"::"Negative Adjmt.");
                            LineConsumption.Validate("Gen. Bus. Posting Group", "NXT Dissect Order Header"."Gen. Bus. Posting Group");
                            LineConsumption.Validate("Item No.", ItemLedgerEntry."Item No.");
                            LineConsumption.Validate("Location Code", ItemLedgerEntry."Location Code");
                            LineConsumption.Validate("Bin Code", ItemLedgerEntry."BWK Bin Code");
                            LineConsumption.Validate(Quantity, Abs(ItemLedgerEntry.Quantity));
                            LineConsumption.Validate("Unit of Measure Code", ItemLedgerEntry."Unit of Measure Code");
                            ItemLedgerEntry.CalcFields("Cost Amount (Actual)");
                            LineConsumption.Validate(Amount, ItemLedgerEntry."Cost Amount (Actual)");
                            LineConsumption.Validate("Unit Cost", Round(ItemLedgerEntry."Cost Amount (Actual)" / ItemLedgerEntry.Quantity, 0.01));
                            LineConsumption.Validate("NXT Yield %", ItemLedgerEntry."NXT Yield %");
                            LineConsumption.Validate("NXT Tab Document Line No.", ItemLedgerEntry."NXT Tab Document Line No.");
                            LineConsumption.Validate("NXT Base Unit of Measure", ItemLedgerEntry."NXT Base Unit of Measure");
                            LineConsumption.Validate("NXT Costing Method", ItemLedgerEntry."NXT Costing Method");
                            LineConsumption.Modify(true);
                        until ItemLedgerEntry.Next = 0;
                    end;
                end;
            end;
        }

    }

    trigger OnPreReport()
    var
        myInt: Integer;
    begin
        ShowReportFilter := "NXT Dissect Order Header".GETFILTERS;

        _USERID := UserId;
        _USERID := FunctionCenterII."BWK GetName"(_USERID);
        LineNo := 0;
        LineConsumption.Reset();
        LineConsumption.DeleteAll();
        LineOutPut.Reset();
        LineOutPut.DeleteAll();
    end;

    var
        FunctionCenter: Codeunit "BWK Function Center";
        FunctionCenterII: Codeunit "BWK Function Center II";
        ComInfo_Text: Array[10] of Text[250];
        ShowReportFilter: Text[200];
        _USERID: Text[50];

        ProductCostperUnit: Decimal; //11
        fixcostfortiprooteperUnit: Decimal;//12
        FixCosttiprooteTotal: Decimal;//13
        CostforTongueBodyTotal: Decimal;//14
        CostforTongueBodyperUnit: Decimal;//15
        ItemJournalLineOut: Record "Item Journal Line";
        ItemJournalLineConsump: Record "Item Journal Line";
        ItemLedgerEntry: Record "Item Ledger Entry";
        LineNo: Integer;

    procedure GetLastDocLineno(pTemplate: Code[10]; pBatch: Code[10]; p_DocNo: Code[20]; p_Positive: Boolean): Integer
    var
        ItemJournalLine: Record "Item Journal Line";
        TabLineNo: Integer;
    begin
        if p_Positive then begin
            ItemJournalLine.copy(LineOutPut);
            LineOutPut.Reset();
            LineOutPut.SetFilter("Journal Template Name", '%1', pTemplate);
            LineOutPut.SetFilter("Journal Batch Name", '%1', pBatch);
            LineOutPut.SetFilter("Document No.", '%1', p_DocNo);
            LineOutPut.SetFilter("Entry Type", '%1', LineOutPut."Entry Type"::"Positive Adjmt.");
            if LineOutPut.FindLast() then
                TabLineNo := LineOutPut."NXT Tab Document Line No.";

            TabLineNo += 1;
            LineOutPut.copy(ItemJournalLine);
            exit(TabLineNo);
        end else begin
            ItemJournalLine.copy(LineConsumption);
            LineConsumption.Reset();
            LineConsumption.SetFilter("Journal Template Name", '%1', pTemplate);
            LineConsumption.SetFilter("Journal Batch Name", '%1', pBatch);
            LineConsumption.SetFilter("Document No.", '%1', p_DocNo);
            LineConsumption.SetFilter("Entry Type", '%1', LineConsumption."Entry Type"::"Negative Adjmt.");
            if LineConsumption.FindLast() then
                TabLineNo := LineConsumption."NXT Tab Document Line No.";

            TabLineNo += 1;
            LineConsumption.copy(ItemJournalLine);
            exit(TabLineNo);
        end;

    end;
}
//Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297