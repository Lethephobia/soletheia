import 'mint_extension_type_id.dart';

/// Token-2022 ExtensionType discriminants that apply to mints.
enum MintExtensionType {
  transferFeeConfig(1, 'TransferFeeConfig'),
  mintCloseAuthority(3, 'MintCloseAuthority'),
  confidentialTransferMint(4, 'ConfidentialTransferMint'),
  defaultAccountState(6, 'DefaultAccountState'),
  nonTransferable(9, 'NonTransferable'),
  interestBearingConfig(10, 'InterestBearingConfig'),
  permanentDelegate(12, 'PermanentDelegate'),
  transferHook(14, 'TransferHook'),
  confidentialTransferFeeConfig(16, 'ConfidentialTransferFeeConfig'),
  metadataPointer(18, 'MetadataPointer'),
  tokenMetadata(19, 'TokenMetadata'),
  groupPointer(20, 'GroupPointer'),
  tokenGroup(21, 'TokenGroup'),
  groupMemberPointer(22, 'GroupMemberPointer'),
  tokenGroupMember(23, 'TokenGroupMember'),
  confidentialMintBurn(24, 'ConfidentialMintBurn'),
  scaledUiAmount(25, 'ScaledUiAmount'),
  pausable(26, 'Pausable'),
  permissionedBurn(28, 'PermissionedBurn');

  const MintExtensionType(this._wireId, this.protocolName);

  final int _wireId;
  final String protocolName;

  MintExtensionTypeId get id => MintExtensionTypeId(_wireId);

  static final _byId = {for (final type in values) type.id: type};

  static MintExtensionType? fromId(MintExtensionTypeId id) => _byId[id];
}
