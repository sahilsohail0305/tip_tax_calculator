// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calculation_history.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CalculationHistoryAdapter extends TypeAdapter<CalculationHistory> {
  @override
  final int typeId = 0;

  @override
  CalculationHistory read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CalculationHistory(
      id: fields[0] as String?,
      subtotal: fields[1] as double,
      taxRate: fields[2] as double,
      tipRate: fields[3] as double,
      taxAmount: fields[4] as double,
      tipAmount: fields[5] as double,
      total: fields[6] as double,
      createdAt: fields[7] as DateTime?,
      splitCount: fields[8] as int,
      perPersonAmount: fields[9] as double,
      currency: fields[10] as String,
      label: fields[11] as String,
    );
  }

  @override
  void write(BinaryWriter writer, CalculationHistory obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.subtotal)
      ..writeByte(2)
      ..write(obj.taxRate)
      ..writeByte(3)
      ..write(obj.tipRate)
      ..writeByte(4)
      ..write(obj.taxAmount)
      ..writeByte(5)
      ..write(obj.tipAmount)
      ..writeByte(6)
      ..write(obj.total)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.splitCount)
      ..writeByte(9)
      ..write(obj.perPersonAmount)
      ..writeByte(10)
      ..write(obj.currency)
      ..writeByte(11)
      ..write(obj.label);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CalculationHistoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
