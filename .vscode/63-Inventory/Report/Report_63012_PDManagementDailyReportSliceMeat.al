//Customize BW.WW LEK Wannarat 21-10-2024 
report 63012 "NXT PD Management-Dissect"
{
    Caption = 'NXT Dissect-PD Management Daily Report_Slice Meat';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = '.\.vscode\63-Inventory\ReportDesigner\Report_63012_DissectPDManDailyReportSliceMeat.rdl';

    dataset
    {
        dataitem("NXT Dissect Order Header"; "NXT Dissect Order Header")
        {
            RequestFilterFields = "Posting Date", "Item No.";
            DataItemTableView = where(Status = const(Posted));
            column(No_OutHead; "No.") { }
            column(Item_No_OutHead; "Item No.") { }
            column(Description_OutHead; Description) { }
            column(Posting_Date_OutHead; Format("Posting Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(USERID; _USERID) { }
            column(ShowReportFilter; ShowReportFilter) { }

            dataitem(LineOutPut; "Item Ledger Entry")
            {
                DataItemTableView = sorting("Entry No.") where("Entry Type" = filter("Entry Type"::"Positive Adjmt."));
                DataItemLink = "Document No." = field("No.");

                column(Document_No_OutputLine; "Document No.") { }
                column(Item_No_QutputLine; "Item No.") { }
                column(Description_QutputLine; Description) { }
                column(Quantity_QutputLine; Abs(Quantity)) { }
                column(Unit_Cost_QutputLine; GDecUnitCost_Out) { }
                column(Amount_QutputLine; "Cost Amount (Actual)") { }
                column(Spec; Spec) { }
                column(Quantity_Pack; Quantity_Pack) { }

                dataitem(LineConsumption; "Item Ledger Entry")
                {
                    DataItemTableView = sorting("Entry No.") where("Entry Type" = filter("Entry Type"::"Negative Adjmt."));
                    DataItemLink = "Document No." = field("Document No.");

                    column(Document_No_ConsumpLine; "Document No.") { }
                    column(Item_No_ConsumpLine; "Item No.") { }
                    column(Description_ConsumpLine; Description) { }
                    column(Quantity_ConsumpLine; Abs(Quantity)) { }
                    column(Unit_Cost_ConsumpLine; GDecUnitCost_Consump) { }
                    column(Amount_ConsumpLine; "Cost Amount (Actual)") { }
                    column(NXT_Yield__; YieldItem) { }
                    column(SettingYield; SettingYield) { }
                    column(DiffYield; DiffYield) { }
                    column(CostAfterProcessing; CostAfterProcessing) { }
                    column(CostXProductWeight; CostXProductWeight) { }

                    trigger OnAfterGetRecord()
                    var
                        LItem: Record Item;
                    begin
                        LineConsumption.CalcFields("Cost Amount (Actual)");
                        If LineOutPut.Quantity <> 0 then
                            GDecUnitCost_Consump := Round(LineConsumption."Cost Amount (Actual)" / LineConsumption.Quantity, 0.01);

                        Litem.Reset();
                        Litem.SetFilter("No.", '%1', LineConsumption."Item No.");
                        if Litem.FindFirst() then begin
                            SettingYield := Litem."NXT Setting Yield(%)";
                        end;

                        YieldItem := (LineOutPut.Quantity / Abs(LineConsumption.Quantity)) * 100;
                        DiffYield := YieldItem - SettingYield;
                        if DiffYield <> 0 then
                            CostAfterProcessing := (GDecUnitCost_Consump / DiffYield) * 100;
                        CostXProductWeight := CostAfterProcessing * LineOutPut.Quantity;
                    end;
                }
                trigger OnAfterGetRecord()
                var
                    LItem: Record Item;
                    lrecItemUoM: Record "Item Unit of Measure";
                begin
                    LineOutPut.CalcFields("Cost Amount (Actual)");

                    If LineOutPut.Quantity <> 0 then
                        GDecUnitCost_Out := Round(LineOutPut."Cost Amount (Actual)" / LineOutPut.Quantity, 0.01);

                    LItem.Reset();
                    LItem.SetFilter("No.", '%1', LineOutPut."Item No.");
                    LItem.SetFilter("Costing Method", '%1', LItem."Costing Method"::Standard);
                    if LItem.FindFirst() then begin
                        fixcostfortiprooteperUnit := LItem."Standard Cost"; //12
                        FixCosttiprooteTotal := LineOutPut."Cost Amount (Actual)"; //13
                        CostforTongueBodyTotal := 0; //14
                        CostforTongueBodyperUnit := 0; //15
                    end else begin
                        fixcostfortiprooteperUnit := 0;//12
                        FixCosttiprooteTotal := 0;//13
                        CostforTongueBodyTotal := LineOutPut."Cost Amount (Actual)"; //14
                        CostforTongueBodyperUnit := GDecUnitCost_Out;//15
                    end;

                    Clear(Quantity_Pack);
                    Litem.Reset();
                    Litem.SetFilter("No.", '%1', LineOutPut."Item No.");
                    if Litem.FindFirst() then begin
                        Spec := Litem."NXT Spec";
                        Quantity_Pack := "Convert UoM Kg to PK"(Abs(LineOutPut.Quantity), 'KG', 'PK', LineOutPut."Item No.");
                    end;
                end;
            }


            trigger OnAfterGetRecord()
            var
                LDocNo: Text;
                countComment: Integer;
            begin
                FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);

                if "NXT Dissect Order Header"."Sum Cost per Unit" = 0 then begin
                    "NXT Dissect Order Header".CalcFields("Sum Cons. Amt.", "Sum Output Qty.");
                    if "NXT Dissect Order Header"."Sum Output Qty." <> 0 then
                        ProductCostperUnit := round("NXT Dissect Order Header"."Sum Cons. Amt." / "NXT Dissect Order Header"."Sum Output Qty.", 0.01);
                end else
                    ProductCostperUnit := "NXT Dissect Order Header"."Sum Cost per Unit";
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

    end;

    var
        FunctionCenter: Codeunit "BWK Function Center";
        FunctionCenterII: Codeunit "BWK Function Center II";
        ComInfo_Text: Array[10] of Text[250];
        ShowReportFilter: Text[200];
        _USERID: Text[50];
        GDecUnitCost_Out: Decimal; //Unit Cost Item Ledger Entry
        GDecUnitCost_Consump: Decimal; //Unit Cost Item Ledger Entry
        ProductCostperUnit: Decimal;
        fixcostfortiprooteperUnit: Decimal;
        FixCosttiprooteTotal: Decimal;
        CostforTongueBodyTotal: Decimal;
        CostforTongueBodyperUnit: Decimal;

        Spec: Decimal;
        SettingYield: Decimal;
        DiffYield: Decimal;
        CostAfterProcessing: Decimal;
        CostXProductWeight: Decimal;
        YieldItem: Decimal;
        Quantity_Pack: Decimal;

    //Customize Mongkol.T ASB2503-0161 ---------------------------
    procedure "Convert UoM Kg to PK"(Quantity: Decimal; FromUoM: Code[10]; ToUoM: Code[10]; ItemNo: Code[20]): Decimal
    var
        ItemUoMFrom: Record "Item Unit of Measure";
        ItemUoMTo: Record "Item Unit of Measure";
        FactorFrom: Decimal;
        FactorTo: Decimal;
    begin
        if not ItemUoMFrom.Get(ItemNo, FromUoM) then
            exit(0);

        if not ItemUoMTo.Get(ItemNo, ToUoM) then
            exit(0);

        FactorFrom := ItemUoMFrom."Qty. per Unit of Measure";
        FactorTo := ItemUoMTo."Qty. per Unit of Measure";

        if FactorFrom = 0 then
            exit(0);

        if FactorTo = 0 then
            exit(0);

        exit(Quantity * (FactorFrom / FactorTo));
    end;
    //Customize Mongkol.T ASB2503-0161 ---------------------------

}
//Customize BW.WW LEK Wannarat 21-10-2024 
