## 1.2.0-dev.0

## 1.1.0

 - **FIX**(workspace): harden publishing and correct example session handling. ([16873956](https://github.com/abc873693/ap_common/commit/168739567eb926d3622ce2833f5f189704542b8f))

## 1.0.1-dev.15

 - **REFACTOR**(platform): 以 gal 取代 photo_manager 進行圖片儲存 ([#166](https://github.com/abc873693/ap_common/issues/166)). ([ecbf7072](https://github.com/abc873693/ap_common/commit/ecbf7072188ab6dcc6ce9ba60302e4fcff8f5534))
 - **REFACTOR**: fix lint warnings and replace debugPrint with log. ([67cec8cc](https://github.com/abc873693/ap_common/commit/67cec8cc05e0f5623ef510621787b077f1bf6b3e))
 - **REFACTOR**(platform): use clock package for testable time in notification utils. ([544327a8](https://github.com/abc873693/ap_common/commit/544327a89c570f97f6d28cf234f7b99cb0c944ca))
 - **REFACTOR**(media): replace GeneralResponseCallback with SaveImageResult sealed class. ([2cfc5176](https://github.com/abc873693/ap_common/commit/2cfc51762e25bc361c1420e405a7c444224477e5))
 - **REFACTOR**(l10n): use context-based translation access for reactive locale switching. ([e9429aa1](https://github.com/abc873693/ap_common/commit/e9429aa1bbfc2e97b72e0010d8bebf63777b050d))
 - **REFACTOR**(l10n): restore original i18n variable naming conventions. ([c21ed521](https://github.com/abc873693/ap_common/commit/c21ed521369b6a3f6030da7ac9a9bae6b97d13dd))
 - **REFACTOR**(l10n): update UI packages to use slang translation API. ([697e1e15](https://github.com/abc873693/ap_common/commit/697e1e15b28ab194f71e322da1acf48d14fb2cd2))
 - **REFACTOR**(ui): fix lint errors and improve code quality. ([36a092bd](https://github.com/abc873693/ap_common/commit/36a092bd42002835b5ea2252c15d21f78d39691d))
 - **FIX**(platform): declare intl test dependency. ([0e4f9039](https://github.com/abc873693/ap_common/commit/0e4f903914886d42eedb3586261b27ec893c74ca))
 - **FIX**(test): suppress depend_on_referenced_packages for intl in notification test. ([28678c77](https://github.com/abc873693/ap_common/commit/28678c77751fdda5003ea158827b98b7f692c41e))
 - **FIX**: resolve all pre-existing lint issues across packages. ([84db9998](https://github.com/abc873693/ap_common/commit/84db99986ccfac62b720cbf69f03bc021c154bc5))
 - **FIX**: pub publish requirement. ([1dc81f7d](https://github.com/abc873693/ap_common/commit/1dc81f7dcf5a1445aa14b66b6d2004b7d94ad6b2))
 - **FIX**: packages version constraint. ([8231a423](https://github.com/abc873693/ap_common/commit/8231a423b237d6f38b3531ec4fc2b06e713a6c51))
 - **FEAT**: upgrade package flutter 3.29 compatible. ([54ae5f08](https://github.com/abc873693/ap_common/commit/54ae5f087f95858e551b0a78008072f74faaa17b))
 - **FEAT**: upgrade package for package `web` 1.0.0. ([c0ac3e33](https://github.com/abc873693/ap_common/commit/c0ac3e331b64a436e909a8ec7ab2983974ae37a4))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([803b2dcb](https://github.com/abc873693/ap_common/commit/803b2dcbb37d970de803670c7a76404356c4a651))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([55b2fa00](https://github.com/abc873693/ap_common/commit/55b2fa00ea5fa4dafb15fc19e19b33dd9d72ef92))

## 1.0.1-dev.14

 - **REFACTOR**(platform): 以 gal 取代 photo_manager 進行圖片儲存 ([#166](https://github.com/abc873693/ap_common/issues/166)). ([ecbf7072](https://github.com/abc873693/ap_common/commit/ecbf7072188ab6dcc6ce9ba60302e4fcff8f5534))
 - **REFACTOR**: fix lint warnings and replace debugPrint with log. ([67cec8cc](https://github.com/abc873693/ap_common/commit/67cec8cc05e0f5623ef510621787b077f1bf6b3e))
 - **REFACTOR**(platform): use clock package for testable time in notification utils. ([544327a8](https://github.com/abc873693/ap_common/commit/544327a89c570f97f6d28cf234f7b99cb0c944ca))
 - **REFACTOR**(media): replace GeneralResponseCallback with SaveImageResult sealed class. ([2cfc5176](https://github.com/abc873693/ap_common/commit/2cfc51762e25bc361c1420e405a7c444224477e5))
 - **REFACTOR**(l10n): use context-based translation access for reactive locale switching. ([e9429aa1](https://github.com/abc873693/ap_common/commit/e9429aa1bbfc2e97b72e0010d8bebf63777b050d))
 - **REFACTOR**(l10n): restore original i18n variable naming conventions. ([c21ed521](https://github.com/abc873693/ap_common/commit/c21ed521369b6a3f6030da7ac9a9bae6b97d13dd))
 - **REFACTOR**(l10n): update UI packages to use slang translation API. ([697e1e15](https://github.com/abc873693/ap_common/commit/697e1e15b28ab194f71e322da1acf48d14fb2cd2))
 - **REFACTOR**(ui): fix lint errors and improve code quality. ([36a092bd](https://github.com/abc873693/ap_common/commit/36a092bd42002835b5ea2252c15d21f78d39691d))
 - **FIX**(test): suppress depend_on_referenced_packages for intl in notification test. ([28678c77](https://github.com/abc873693/ap_common/commit/28678c77751fdda5003ea158827b98b7f692c41e))
 - **FIX**: resolve all pre-existing lint issues across packages. ([84db9998](https://github.com/abc873693/ap_common/commit/84db99986ccfac62b720cbf69f03bc021c154bc5))
 - **FIX**: pub publish requirement. ([1dc81f7d](https://github.com/abc873693/ap_common/commit/1dc81f7dcf5a1445aa14b66b6d2004b7d94ad6b2))
 - **FIX**: packages version constraint. ([8231a423](https://github.com/abc873693/ap_common/commit/8231a423b237d6f38b3531ec4fc2b06e713a6c51))
 - **FEAT**: upgrade package flutter 3.29 compatible. ([54ae5f08](https://github.com/abc873693/ap_common/commit/54ae5f087f95858e551b0a78008072f74faaa17b))
 - **FEAT**: upgrade package for package `web` 1.0.0. ([c0ac3e33](https://github.com/abc873693/ap_common/commit/c0ac3e331b64a436e909a8ec7ab2983974ae37a4))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([803b2dcb](https://github.com/abc873693/ap_common/commit/803b2dcbb37d970de803670c7a76404356c4a651))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([55b2fa00](https://github.com/abc873693/ap_common/commit/55b2fa00ea5fa4dafb15fc19e19b33dd9d72ef92))

## 1.0.1-dev.13

 - **REFACTOR**(platform): 以 gal 取代 photo_manager 進行圖片儲存 ([#166](https://github.com/abc873693/ap_common/issues/166)). ([ecbf7072](https://github.com/abc873693/ap_common/commit/ecbf7072188ab6dcc6ce9ba60302e4fcff8f5534))
 - **REFACTOR**: fix lint warnings and replace debugPrint with log. ([67cec8cc](https://github.com/abc873693/ap_common/commit/67cec8cc05e0f5623ef510621787b077f1bf6b3e))
 - **REFACTOR**(platform): use clock package for testable time in notification utils. ([544327a8](https://github.com/abc873693/ap_common/commit/544327a89c570f97f6d28cf234f7b99cb0c944ca))
 - **REFACTOR**(media): replace GeneralResponseCallback with SaveImageResult sealed class. ([2cfc5176](https://github.com/abc873693/ap_common/commit/2cfc51762e25bc361c1420e405a7c444224477e5))
 - **REFACTOR**(l10n): use context-based translation access for reactive locale switching. ([e9429aa1](https://github.com/abc873693/ap_common/commit/e9429aa1bbfc2e97b72e0010d8bebf63777b050d))
 - **REFACTOR**(l10n): restore original i18n variable naming conventions. ([c21ed521](https://github.com/abc873693/ap_common/commit/c21ed521369b6a3f6030da7ac9a9bae6b97d13dd))
 - **REFACTOR**(l10n): update UI packages to use slang translation API. ([697e1e15](https://github.com/abc873693/ap_common/commit/697e1e15b28ab194f71e322da1acf48d14fb2cd2))
 - **REFACTOR**(ui): fix lint errors and improve code quality. ([36a092bd](https://github.com/abc873693/ap_common/commit/36a092bd42002835b5ea2252c15d21f78d39691d))
 - **FIX**(test): suppress depend_on_referenced_packages for intl in notification test. ([28678c77](https://github.com/abc873693/ap_common/commit/28678c77751fdda5003ea158827b98b7f692c41e))
 - **FIX**: resolve all pre-existing lint issues across packages. ([84db9998](https://github.com/abc873693/ap_common/commit/84db99986ccfac62b720cbf69f03bc021c154bc5))
 - **FIX**: pub publish requirement. ([1dc81f7d](https://github.com/abc873693/ap_common/commit/1dc81f7dcf5a1445aa14b66b6d2004b7d94ad6b2))
 - **FIX**: packages version constraint. ([8231a423](https://github.com/abc873693/ap_common/commit/8231a423b237d6f38b3531ec4fc2b06e713a6c51))
 - **FEAT**: upgrade package flutter 3.29 compatible. ([54ae5f08](https://github.com/abc873693/ap_common/commit/54ae5f087f95858e551b0a78008072f74faaa17b))
 - **FEAT**: upgrade package for package `web` 1.0.0. ([c0ac3e33](https://github.com/abc873693/ap_common/commit/c0ac3e331b64a436e909a8ec7ab2983974ae37a4))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([803b2dcb](https://github.com/abc873693/ap_common/commit/803b2dcbb37d970de803670c7a76404356c4a651))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([55b2fa00](https://github.com/abc873693/ap_common/commit/55b2fa00ea5fa4dafb15fc19e19b33dd9d72ef92))

## 1.0.1-dev.12

 - **REFACTOR**: fix lint warnings and replace debugPrint with log. ([67cec8cc](https://github.com/abc873693/ap_common/commit/67cec8cc05e0f5623ef510621787b077f1bf6b3e))
 - **REFACTOR**(platform): use clock package for testable time in notification utils. ([544327a8](https://github.com/abc873693/ap_common/commit/544327a89c570f97f6d28cf234f7b99cb0c944ca))
 - **REFACTOR**(media): replace GeneralResponseCallback with SaveImageResult sealed class. ([2cfc5176](https://github.com/abc873693/ap_common/commit/2cfc51762e25bc361c1420e405a7c444224477e5))
 - **REFACTOR**(l10n): use context-based translation access for reactive locale switching. ([e9429aa1](https://github.com/abc873693/ap_common/commit/e9429aa1bbfc2e97b72e0010d8bebf63777b050d))
 - **REFACTOR**(l10n): restore original i18n variable naming conventions. ([c21ed521](https://github.com/abc873693/ap_common/commit/c21ed521369b6a3f6030da7ac9a9bae6b97d13dd))
 - **REFACTOR**(l10n): update UI packages to use slang translation API. ([697e1e15](https://github.com/abc873693/ap_common/commit/697e1e15b28ab194f71e322da1acf48d14fb2cd2))
 - **REFACTOR**(ui): fix lint errors and improve code quality. ([36a092bd](https://github.com/abc873693/ap_common/commit/36a092bd42002835b5ea2252c15d21f78d39691d))
 - **FIX**(test): suppress depend_on_referenced_packages for intl in notification test. ([28678c77](https://github.com/abc873693/ap_common/commit/28678c77751fdda5003ea158827b98b7f692c41e))
 - **FIX**: resolve all pre-existing lint issues across packages. ([84db9998](https://github.com/abc873693/ap_common/commit/84db99986ccfac62b720cbf69f03bc021c154bc5))
 - **FIX**: pub publish requirement. ([1dc81f7d](https://github.com/abc873693/ap_common/commit/1dc81f7dcf5a1445aa14b66b6d2004b7d94ad6b2))
 - **FIX**: packages version constraint. ([8231a423](https://github.com/abc873693/ap_common/commit/8231a423b237d6f38b3531ec4fc2b06e713a6c51))
 - **FEAT**: upgrade package flutter 3.29 compatible. ([54ae5f08](https://github.com/abc873693/ap_common/commit/54ae5f087f95858e551b0a78008072f74faaa17b))
 - **FEAT**: upgrade package for package `web` 1.0.0. ([c0ac3e33](https://github.com/abc873693/ap_common/commit/c0ac3e331b64a436e909a8ec7ab2983974ae37a4))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([803b2dcb](https://github.com/abc873693/ap_common/commit/803b2dcbb37d970de803670c7a76404356c4a651))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([55b2fa00](https://github.com/abc873693/ap_common/commit/55b2fa00ea5fa4dafb15fc19e19b33dd9d72ef92))

## 1.0.1-dev.11

 - **REFACTOR**: fix lint warnings and replace debugPrint with log. ([67cec8cc](https://github.com/abc873693/ap_common/commit/67cec8cc05e0f5623ef510621787b077f1bf6b3e))
 - **REFACTOR**(platform): use clock package for testable time in notification utils. ([544327a8](https://github.com/abc873693/ap_common/commit/544327a89c570f97f6d28cf234f7b99cb0c944ca))
 - **REFACTOR**(media): replace GeneralResponseCallback with SaveImageResult sealed class. ([2cfc5176](https://github.com/abc873693/ap_common/commit/2cfc51762e25bc361c1420e405a7c444224477e5))
 - **REFACTOR**(l10n): use context-based translation access for reactive locale switching. ([e9429aa1](https://github.com/abc873693/ap_common/commit/e9429aa1bbfc2e97b72e0010d8bebf63777b050d))
 - **REFACTOR**(l10n): restore original i18n variable naming conventions. ([c21ed521](https://github.com/abc873693/ap_common/commit/c21ed521369b6a3f6030da7ac9a9bae6b97d13dd))
 - **REFACTOR**(l10n): update UI packages to use slang translation API. ([697e1e15](https://github.com/abc873693/ap_common/commit/697e1e15b28ab194f71e322da1acf48d14fb2cd2))
 - **REFACTOR**(ui): fix lint errors and improve code quality. ([36a092bd](https://github.com/abc873693/ap_common/commit/36a092bd42002835b5ea2252c15d21f78d39691d))
 - **FIX**(test): suppress depend_on_referenced_packages for intl in notification test. ([28678c77](https://github.com/abc873693/ap_common/commit/28678c77751fdda5003ea158827b98b7f692c41e))
 - **FIX**: resolve all pre-existing lint issues across packages. ([84db9998](https://github.com/abc873693/ap_common/commit/84db99986ccfac62b720cbf69f03bc021c154bc5))
 - **FIX**: pub publish requirement. ([1dc81f7d](https://github.com/abc873693/ap_common/commit/1dc81f7dcf5a1445aa14b66b6d2004b7d94ad6b2))
 - **FIX**: packages version constraint. ([8231a423](https://github.com/abc873693/ap_common/commit/8231a423b237d6f38b3531ec4fc2b06e713a6c51))
 - **FEAT**: upgrade package flutter 3.29 compatible. ([54ae5f08](https://github.com/abc873693/ap_common/commit/54ae5f087f95858e551b0a78008072f74faaa17b))
 - **FEAT**: upgrade package for package `web` 1.0.0. ([c0ac3e33](https://github.com/abc873693/ap_common/commit/c0ac3e331b64a436e909a8ec7ab2983974ae37a4))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([803b2dcb](https://github.com/abc873693/ap_common/commit/803b2dcbb37d970de803670c7a76404356c4a651))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([55b2fa00](https://github.com/abc873693/ap_common/commit/55b2fa00ea5fa4dafb15fc19e19b33dd9d72ef92))

## 1.0.1-dev.10

 - **REFACTOR**: fix lint warnings and replace debugPrint with log. ([67cec8cc](https://github.com/abc873693/ap_common/commit/67cec8cc05e0f5623ef510621787b077f1bf6b3e))
 - **REFACTOR**(platform): use clock package for testable time in notification utils. ([544327a8](https://github.com/abc873693/ap_common/commit/544327a89c570f97f6d28cf234f7b99cb0c944ca))
 - **REFACTOR**(media): replace GeneralResponseCallback with SaveImageResult sealed class. ([2cfc5176](https://github.com/abc873693/ap_common/commit/2cfc51762e25bc361c1420e405a7c444224477e5))
 - **REFACTOR**(l10n): use context-based translation access for reactive locale switching. ([e9429aa1](https://github.com/abc873693/ap_common/commit/e9429aa1bbfc2e97b72e0010d8bebf63777b050d))
 - **REFACTOR**(l10n): restore original i18n variable naming conventions. ([c21ed521](https://github.com/abc873693/ap_common/commit/c21ed521369b6a3f6030da7ac9a9bae6b97d13dd))
 - **REFACTOR**(l10n): update UI packages to use slang translation API. ([697e1e15](https://github.com/abc873693/ap_common/commit/697e1e15b28ab194f71e322da1acf48d14fb2cd2))
 - **REFACTOR**(ui): fix lint errors and improve code quality. ([36a092bd](https://github.com/abc873693/ap_common/commit/36a092bd42002835b5ea2252c15d21f78d39691d))
 - **FIX**(test): suppress depend_on_referenced_packages for intl in notification test. ([28678c77](https://github.com/abc873693/ap_common/commit/28678c77751fdda5003ea158827b98b7f692c41e))
 - **FIX**: resolve all pre-existing lint issues across packages. ([84db9998](https://github.com/abc873693/ap_common/commit/84db99986ccfac62b720cbf69f03bc021c154bc5))
 - **FIX**: pub publish requirement. ([1dc81f7d](https://github.com/abc873693/ap_common/commit/1dc81f7dcf5a1445aa14b66b6d2004b7d94ad6b2))
 - **FIX**: packages version constraint. ([8231a423](https://github.com/abc873693/ap_common/commit/8231a423b237d6f38b3531ec4fc2b06e713a6c51))
 - **FEAT**: upgrade package flutter 3.29 compatible. ([54ae5f08](https://github.com/abc873693/ap_common/commit/54ae5f087f95858e551b0a78008072f74faaa17b))
 - **FEAT**: upgrade package for package `web` 1.0.0. ([c0ac3e33](https://github.com/abc873693/ap_common/commit/c0ac3e331b64a436e909a8ec7ab2983974ae37a4))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([803b2dcb](https://github.com/abc873693/ap_common/commit/803b2dcbb37d970de803670c7a76404356c4a651))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([55b2fa00](https://github.com/abc873693/ap_common/commit/55b2fa00ea5fa4dafb15fc19e19b33dd9d72ef92))

## 1.0.1-dev.9

 - **REFACTOR**: fix lint warnings and replace debugPrint with log. ([67cec8cc](https://github.com/abc873693/ap_common/commit/67cec8cc05e0f5623ef510621787b077f1bf6b3e))
 - **REFACTOR**(platform): use clock package for testable time in notification utils. ([544327a8](https://github.com/abc873693/ap_common/commit/544327a89c570f97f6d28cf234f7b99cb0c944ca))
 - **REFACTOR**(media): replace GeneralResponseCallback with SaveImageResult sealed class. ([2cfc5176](https://github.com/abc873693/ap_common/commit/2cfc51762e25bc361c1420e405a7c444224477e5))
 - **REFACTOR**(l10n): use context-based translation access for reactive locale switching. ([e9429aa1](https://github.com/abc873693/ap_common/commit/e9429aa1bbfc2e97b72e0010d8bebf63777b050d))
 - **REFACTOR**(l10n): restore original i18n variable naming conventions. ([c21ed521](https://github.com/abc873693/ap_common/commit/c21ed521369b6a3f6030da7ac9a9bae6b97d13dd))
 - **REFACTOR**(l10n): update UI packages to use slang translation API. ([697e1e15](https://github.com/abc873693/ap_common/commit/697e1e15b28ab194f71e322da1acf48d14fb2cd2))
 - **REFACTOR**(ui): fix lint errors and improve code quality. ([36a092bd](https://github.com/abc873693/ap_common/commit/36a092bd42002835b5ea2252c15d21f78d39691d))
 - **FIX**(test): suppress depend_on_referenced_packages for intl in notification test. ([28678c77](https://github.com/abc873693/ap_common/commit/28678c77751fdda5003ea158827b98b7f692c41e))
 - **FIX**: resolve all pre-existing lint issues across packages. ([84db9998](https://github.com/abc873693/ap_common/commit/84db99986ccfac62b720cbf69f03bc021c154bc5))
 - **FIX**: pub publish requirement. ([1dc81f7d](https://github.com/abc873693/ap_common/commit/1dc81f7dcf5a1445aa14b66b6d2004b7d94ad6b2))
 - **FIX**: packages version constraint. ([8231a423](https://github.com/abc873693/ap_common/commit/8231a423b237d6f38b3531ec4fc2b06e713a6c51))
 - **FEAT**: upgrade package flutter 3.29 compatible. ([54ae5f08](https://github.com/abc873693/ap_common/commit/54ae5f087f95858e551b0a78008072f74faaa17b))
 - **FEAT**: upgrade package for package `web` 1.0.0. ([c0ac3e33](https://github.com/abc873693/ap_common/commit/c0ac3e331b64a436e909a8ec7ab2983974ae37a4))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([803b2dcb](https://github.com/abc873693/ap_common/commit/803b2dcbb37d970de803670c7a76404356c4a651))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([55b2fa00](https://github.com/abc873693/ap_common/commit/55b2fa00ea5fa4dafb15fc19e19b33dd9d72ef92))

## 1.0.1-dev.8

 - **REFACTOR**: fix lint warnings and replace debugPrint with log. ([67cec8cc](https://github.com/abc873693/ap_common/commit/67cec8cc05e0f5623ef510621787b077f1bf6b3e))
 - **REFACTOR**(platform): use clock package for testable time in notification utils. ([544327a8](https://github.com/abc873693/ap_common/commit/544327a89c570f97f6d28cf234f7b99cb0c944ca))
 - **REFACTOR**(media): replace GeneralResponseCallback with SaveImageResult sealed class. ([2cfc5176](https://github.com/abc873693/ap_common/commit/2cfc51762e25bc361c1420e405a7c444224477e5))
 - **REFACTOR**(l10n): use context-based translation access for reactive locale switching. ([e9429aa1](https://github.com/abc873693/ap_common/commit/e9429aa1bbfc2e97b72e0010d8bebf63777b050d))
 - **REFACTOR**(l10n): restore original i18n variable naming conventions. ([c21ed521](https://github.com/abc873693/ap_common/commit/c21ed521369b6a3f6030da7ac9a9bae6b97d13dd))
 - **REFACTOR**(l10n): update UI packages to use slang translation API. ([697e1e15](https://github.com/abc873693/ap_common/commit/697e1e15b28ab194f71e322da1acf48d14fb2cd2))
 - **REFACTOR**(ui): fix lint errors and improve code quality. ([36a092bd](https://github.com/abc873693/ap_common/commit/36a092bd42002835b5ea2252c15d21f78d39691d))
 - **FIX**(test): suppress depend_on_referenced_packages for intl in notification test. ([28678c77](https://github.com/abc873693/ap_common/commit/28678c77751fdda5003ea158827b98b7f692c41e))
 - **FIX**: resolve all pre-existing lint issues across packages. ([84db9998](https://github.com/abc873693/ap_common/commit/84db99986ccfac62b720cbf69f03bc021c154bc5))
 - **FIX**: pub publish requirement. ([1dc81f7d](https://github.com/abc873693/ap_common/commit/1dc81f7dcf5a1445aa14b66b6d2004b7d94ad6b2))
 - **FIX**: packages version constraint. ([8231a423](https://github.com/abc873693/ap_common/commit/8231a423b237d6f38b3531ec4fc2b06e713a6c51))
 - **FEAT**: upgrade package flutter 3.29 compatible. ([54ae5f08](https://github.com/abc873693/ap_common/commit/54ae5f087f95858e551b0a78008072f74faaa17b))
 - **FEAT**: upgrade package for package `web` 1.0.0. ([c0ac3e33](https://github.com/abc873693/ap_common/commit/c0ac3e331b64a436e909a8ec7ab2983974ae37a4))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([803b2dcb](https://github.com/abc873693/ap_common/commit/803b2dcbb37d970de803670c7a76404356c4a651))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([55b2fa00](https://github.com/abc873693/ap_common/commit/55b2fa00ea5fa4dafb15fc19e19b33dd9d72ef92))

## 1.0.1-dev.7

 - **REFACTOR**: fix lint warnings and replace debugPrint with log. ([67cec8cc](https://github.com/abc873693/ap_common/commit/67cec8cc05e0f5623ef510621787b077f1bf6b3e))
 - **REFACTOR**(platform): use clock package for testable time in notification utils. ([544327a8](https://github.com/abc873693/ap_common/commit/544327a89c570f97f6d28cf234f7b99cb0c944ca))
 - **REFACTOR**(media): replace GeneralResponseCallback with SaveImageResult sealed class. ([2cfc5176](https://github.com/abc873693/ap_common/commit/2cfc51762e25bc361c1420e405a7c444224477e5))
 - **REFACTOR**(l10n): use context-based translation access for reactive locale switching. ([e9429aa1](https://github.com/abc873693/ap_common/commit/e9429aa1bbfc2e97b72e0010d8bebf63777b050d))
 - **REFACTOR**(l10n): restore original i18n variable naming conventions. ([c21ed521](https://github.com/abc873693/ap_common/commit/c21ed521369b6a3f6030da7ac9a9bae6b97d13dd))
 - **REFACTOR**(l10n): update UI packages to use slang translation API. ([697e1e15](https://github.com/abc873693/ap_common/commit/697e1e15b28ab194f71e322da1acf48d14fb2cd2))
 - **REFACTOR**(ui): fix lint errors and improve code quality. ([36a092bd](https://github.com/abc873693/ap_common/commit/36a092bd42002835b5ea2252c15d21f78d39691d))
 - **FIX**(test): suppress depend_on_referenced_packages for intl in notification test. ([28678c77](https://github.com/abc873693/ap_common/commit/28678c77751fdda5003ea158827b98b7f692c41e))
 - **FIX**: resolve all pre-existing lint issues across packages. ([84db9998](https://github.com/abc873693/ap_common/commit/84db99986ccfac62b720cbf69f03bc021c154bc5))
 - **FIX**: pub publish requirement. ([1dc81f7d](https://github.com/abc873693/ap_common/commit/1dc81f7dcf5a1445aa14b66b6d2004b7d94ad6b2))
 - **FIX**: packages version constraint. ([8231a423](https://github.com/abc873693/ap_common/commit/8231a423b237d6f38b3531ec4fc2b06e713a6c51))
 - **FEAT**: upgrade package flutter 3.29 compatible. ([54ae5f08](https://github.com/abc873693/ap_common/commit/54ae5f087f95858e551b0a78008072f74faaa17b))
 - **FEAT**: upgrade package for package `web` 1.0.0. ([c0ac3e33](https://github.com/abc873693/ap_common/commit/c0ac3e331b64a436e909a8ec7ab2983974ae37a4))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([803b2dcb](https://github.com/abc873693/ap_common/commit/803b2dcbb37d970de803670c7a76404356c4a651))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([55b2fa00](https://github.com/abc873693/ap_common/commit/55b2fa00ea5fa4dafb15fc19e19b33dd9d72ef92))

## 1.0.1-dev.6

 - **REFACTOR**(platform): use clock package for testable time in notification utils. ([544327a8](https://github.com/abc873693/ap_common/commit/544327a89c570f97f6d28cf234f7b99cb0c944ca))
 - **REFACTOR**(media): replace GeneralResponseCallback with SaveImageResult sealed class. ([2cfc5176](https://github.com/abc873693/ap_common/commit/2cfc51762e25bc361c1420e405a7c444224477e5))
 - **REFACTOR**(l10n): use context-based translation access for reactive locale switching. ([e9429aa1](https://github.com/abc873693/ap_common/commit/e9429aa1bbfc2e97b72e0010d8bebf63777b050d))
 - **REFACTOR**(l10n): restore original i18n variable naming conventions. ([c21ed521](https://github.com/abc873693/ap_common/commit/c21ed521369b6a3f6030da7ac9a9bae6b97d13dd))
 - **REFACTOR**(l10n): update UI packages to use slang translation API. ([697e1e15](https://github.com/abc873693/ap_common/commit/697e1e15b28ab194f71e322da1acf48d14fb2cd2))
 - **REFACTOR**(ui): fix lint errors and improve code quality. ([36a092bd](https://github.com/abc873693/ap_common/commit/36a092bd42002835b5ea2252c15d21f78d39691d))
 - **FIX**(test): suppress depend_on_referenced_packages for intl in notification test. ([28678c77](https://github.com/abc873693/ap_common/commit/28678c77751fdda5003ea158827b98b7f692c41e))
 - **FIX**: resolve all pre-existing lint issues across packages. ([84db9998](https://github.com/abc873693/ap_common/commit/84db99986ccfac62b720cbf69f03bc021c154bc5))
 - **FIX**: pub publish requirement. ([1dc81f7d](https://github.com/abc873693/ap_common/commit/1dc81f7dcf5a1445aa14b66b6d2004b7d94ad6b2))
 - **FIX**: packages version constraint. ([8231a423](https://github.com/abc873693/ap_common/commit/8231a423b237d6f38b3531ec4fc2b06e713a6c51))
 - **FEAT**: upgrade package flutter 3.29 compatible. ([54ae5f08](https://github.com/abc873693/ap_common/commit/54ae5f087f95858e551b0a78008072f74faaa17b))
 - **FEAT**: upgrade package for package `web` 1.0.0. ([c0ac3e33](https://github.com/abc873693/ap_common/commit/c0ac3e331b64a436e909a8ec7ab2983974ae37a4))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([803b2dcb](https://github.com/abc873693/ap_common/commit/803b2dcbb37d970de803670c7a76404356c4a651))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([55b2fa00](https://github.com/abc873693/ap_common/commit/55b2fa00ea5fa4dafb15fc19e19b33dd9d72ef92))

## 1.0.1-dev.5

 - **REFACTOR**(platform): use clock package for testable time in notification utils. ([544327a8](https://github.com/abc873693/ap_common/commit/544327a89c570f97f6d28cf234f7b99cb0c944ca))
 - **REFACTOR**(media): replace GeneralResponseCallback with SaveImageResult sealed class. ([2cfc5176](https://github.com/abc873693/ap_common/commit/2cfc51762e25bc361c1420e405a7c444224477e5))
 - **REFACTOR**(l10n): use context-based translation access for reactive locale switching. ([e9429aa1](https://github.com/abc873693/ap_common/commit/e9429aa1bbfc2e97b72e0010d8bebf63777b050d))
 - **REFACTOR**(l10n): restore original i18n variable naming conventions. ([c21ed521](https://github.com/abc873693/ap_common/commit/c21ed521369b6a3f6030da7ac9a9bae6b97d13dd))
 - **REFACTOR**(l10n): update UI packages to use slang translation API. ([697e1e15](https://github.com/abc873693/ap_common/commit/697e1e15b28ab194f71e322da1acf48d14fb2cd2))
 - **REFACTOR**(ui): fix lint errors and improve code quality. ([36a092bd](https://github.com/abc873693/ap_common/commit/36a092bd42002835b5ea2252c15d21f78d39691d))
 - **FIX**(test): suppress depend_on_referenced_packages for intl in notification test. ([28678c77](https://github.com/abc873693/ap_common/commit/28678c77751fdda5003ea158827b98b7f692c41e))
 - **FIX**: resolve all pre-existing lint issues across packages. ([84db9998](https://github.com/abc873693/ap_common/commit/84db99986ccfac62b720cbf69f03bc021c154bc5))
 - **FIX**: pub publish requirement. ([1dc81f7d](https://github.com/abc873693/ap_common/commit/1dc81f7dcf5a1445aa14b66b6d2004b7d94ad6b2))
 - **FIX**: packages version constraint. ([8231a423](https://github.com/abc873693/ap_common/commit/8231a423b237d6f38b3531ec4fc2b06e713a6c51))
 - **FEAT**: upgrade package flutter 3.29 compatible. ([54ae5f08](https://github.com/abc873693/ap_common/commit/54ae5f087f95858e551b0a78008072f74faaa17b))
 - **FEAT**: upgrade package for package `web` 1.0.0. ([c0ac3e33](https://github.com/abc873693/ap_common/commit/c0ac3e331b64a436e909a8ec7ab2983974ae37a4))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([803b2dcb](https://github.com/abc873693/ap_common/commit/803b2dcbb37d970de803670c7a76404356c4a651))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([55b2fa00](https://github.com/abc873693/ap_common/commit/55b2fa00ea5fa4dafb15fc19e19b33dd9d72ef92))

## 1.0.1-dev.4

 - **REFACTOR**(platform): use clock package for testable time in notification utils. ([544327a8](https://github.com/abc873693/ap_common/commit/544327a89c570f97f6d28cf234f7b99cb0c944ca))
 - **REFACTOR**(media): replace GeneralResponseCallback with SaveImageResult sealed class. ([2cfc5176](https://github.com/abc873693/ap_common/commit/2cfc51762e25bc361c1420e405a7c444224477e5))
 - **REFACTOR**(l10n): use context-based translation access for reactive locale switching. ([e9429aa1](https://github.com/abc873693/ap_common/commit/e9429aa1bbfc2e97b72e0010d8bebf63777b050d))
 - **REFACTOR**(l10n): restore original i18n variable naming conventions. ([c21ed521](https://github.com/abc873693/ap_common/commit/c21ed521369b6a3f6030da7ac9a9bae6b97d13dd))
 - **REFACTOR**(l10n): update UI packages to use slang translation API. ([697e1e15](https://github.com/abc873693/ap_common/commit/697e1e15b28ab194f71e322da1acf48d14fb2cd2))
 - **REFACTOR**(ui): fix lint errors and improve code quality. ([36a092bd](https://github.com/abc873693/ap_common/commit/36a092bd42002835b5ea2252c15d21f78d39691d))
 - **FIX**(test): suppress depend_on_referenced_packages for intl in notification test. ([28678c77](https://github.com/abc873693/ap_common/commit/28678c77751fdda5003ea158827b98b7f692c41e))
 - **FIX**: resolve all pre-existing lint issues across packages. ([84db9998](https://github.com/abc873693/ap_common/commit/84db99986ccfac62b720cbf69f03bc021c154bc5))
 - **FIX**: pub publish requirement. ([1dc81f7d](https://github.com/abc873693/ap_common/commit/1dc81f7dcf5a1445aa14b66b6d2004b7d94ad6b2))
 - **FIX**: packages version constraint. ([8231a423](https://github.com/abc873693/ap_common/commit/8231a423b237d6f38b3531ec4fc2b06e713a6c51))
 - **FEAT**: upgrade package flutter 3.29 compatible. ([54ae5f08](https://github.com/abc873693/ap_common/commit/54ae5f087f95858e551b0a78008072f74faaa17b))
 - **FEAT**: upgrade package for package `web` 1.0.0. ([c0ac3e33](https://github.com/abc873693/ap_common/commit/c0ac3e331b64a436e909a8ec7ab2983974ae37a4))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([803b2dcb](https://github.com/abc873693/ap_common/commit/803b2dcbb37d970de803670c7a76404356c4a651))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([55b2fa00](https://github.com/abc873693/ap_common/commit/55b2fa00ea5fa4dafb15fc19e19b33dd9d72ef92))

## 1.0.1-dev.3

 - **REFACTOR**(l10n): use context-based translation access for reactive locale switching. ([e9429aa1](https://github.com/abc873693/ap_common/commit/e9429aa1bbfc2e97b72e0010d8bebf63777b050d))
 - **REFACTOR**(l10n): restore original i18n variable naming conventions. ([c21ed521](https://github.com/abc873693/ap_common/commit/c21ed521369b6a3f6030da7ac9a9bae6b97d13dd))
 - **REFACTOR**(l10n): update UI packages to use slang translation API. ([697e1e15](https://github.com/abc873693/ap_common/commit/697e1e15b28ab194f71e322da1acf48d14fb2cd2))
 - **REFACTOR**(ui): fix lint errors and improve code quality. ([36a092bd](https://github.com/abc873693/ap_common/commit/36a092bd42002835b5ea2252c15d21f78d39691d))
 - **FIX**: pub publish requirement. ([1dc81f7d](https://github.com/abc873693/ap_common/commit/1dc81f7dcf5a1445aa14b66b6d2004b7d94ad6b2))
 - **FIX**: packages version constraint. ([8231a423](https://github.com/abc873693/ap_common/commit/8231a423b237d6f38b3531ec4fc2b06e713a6c51))
 - **FEAT**: upgrade package flutter 3.29 compatible. ([54ae5f08](https://github.com/abc873693/ap_common/commit/54ae5f087f95858e551b0a78008072f74faaa17b))
 - **FEAT**: upgrade package for package `web` 1.0.0. ([c0ac3e33](https://github.com/abc873693/ap_common/commit/c0ac3e331b64a436e909a8ec7ab2983974ae37a4))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([803b2dcb](https://github.com/abc873693/ap_common/commit/803b2dcbb37d970de803670c7a76404356c4a651))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([55b2fa00](https://github.com/abc873693/ap_common/commit/55b2fa00ea5fa4dafb15fc19e19b33dd9d72ef92))

## 1.0.1-dev.2

 - **REFACTOR**(l10n): use context-based translation access for reactive locale switching. ([e9429aa1](https://github.com/abc873693/ap_common/commit/e9429aa1bbfc2e97b72e0010d8bebf63777b050d))
 - **REFACTOR**(l10n): restore original i18n variable naming conventions. ([c21ed521](https://github.com/abc873693/ap_common/commit/c21ed521369b6a3f6030da7ac9a9bae6b97d13dd))
 - **REFACTOR**(l10n): update UI packages to use slang translation API. ([697e1e15](https://github.com/abc873693/ap_common/commit/697e1e15b28ab194f71e322da1acf48d14fb2cd2))
 - **REFACTOR**(ui): fix lint errors and improve code quality. ([36a092bd](https://github.com/abc873693/ap_common/commit/36a092bd42002835b5ea2252c15d21f78d39691d))
 - **FIX**: pub publish requirement. ([1dc81f7d](https://github.com/abc873693/ap_common/commit/1dc81f7dcf5a1445aa14b66b6d2004b7d94ad6b2))
 - **FIX**: packages version constraint. ([8231a423](https://github.com/abc873693/ap_common/commit/8231a423b237d6f38b3531ec4fc2b06e713a6c51))
 - **FEAT**: upgrade package flutter 3.29 compatible. ([54ae5f08](https://github.com/abc873693/ap_common/commit/54ae5f087f95858e551b0a78008072f74faaa17b))
 - **FEAT**: upgrade package for package `web` 1.0.0. ([c0ac3e33](https://github.com/abc873693/ap_common/commit/c0ac3e331b64a436e909a8ec7ab2983974ae37a4))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([803b2dcb](https://github.com/abc873693/ap_common/commit/803b2dcbb37d970de803670c7a76404356c4a651))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([55b2fa00](https://github.com/abc873693/ap_common/commit/55b2fa00ea5fa4dafb15fc19e19b33dd9d72ef92))

## 1.0.1-dev.1

 - **REFACTOR**(l10n): use context-based translation access for reactive locale switching. ([e9429aa1](https://github.com/abc873693/ap_common/commit/e9429aa1bbfc2e97b72e0010d8bebf63777b050d))
 - **REFACTOR**(l10n): restore original i18n variable naming conventions. ([c21ed521](https://github.com/abc873693/ap_common/commit/c21ed521369b6a3f6030da7ac9a9bae6b97d13dd))
 - **REFACTOR**(l10n): update UI packages to use slang translation API. ([697e1e15](https://github.com/abc873693/ap_common/commit/697e1e15b28ab194f71e322da1acf48d14fb2cd2))
 - **REFACTOR**(ui): fix lint errors and improve code quality. ([36a092bd](https://github.com/abc873693/ap_common/commit/36a092bd42002835b5ea2252c15d21f78d39691d))
 - **FIX**: pub publish requirement. ([1dc81f7d](https://github.com/abc873693/ap_common/commit/1dc81f7dcf5a1445aa14b66b6d2004b7d94ad6b2))
 - **FIX**: packages version constraint. ([8231a423](https://github.com/abc873693/ap_common/commit/8231a423b237d6f38b3531ec4fc2b06e713a6c51))
 - **FEAT**: upgrade package flutter 3.29 compatible. ([54ae5f08](https://github.com/abc873693/ap_common/commit/54ae5f087f95858e551b0a78008072f74faaa17b))
 - **FEAT**: upgrade package for package `web` 1.0.0. ([c0ac3e33](https://github.com/abc873693/ap_common/commit/c0ac3e331b64a436e909a8ec7ab2983974ae37a4))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([803b2dcb](https://github.com/abc873693/ap_common/commit/803b2dcbb37d970de803670c7a76404356c4a651))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([55b2fa00](https://github.com/abc873693/ap_common/commit/55b2fa00ea5fa4dafb15fc19e19b33dd9d72ef92))

## 1.0.1-dev.0

 - **REFACTOR**(ui): fix lint errors and improve code quality. ([36a092bd](https://github.com/abc873693/ap_common/commit/36a092bd42002835b5ea2252c15d21f78d39691d))

## 1.0.0

## 0.0.5

 - **FEAT**: upgrade package flutter 3.29 compatible. ([54ae5f08](https://github.com/abc873693/ap_common/commit/54ae5f087f95858e551b0a78008072f74faaa17b))

## 0.0.4

 - **FEAT**: upgrade package for package `web` 1.0.0. ([c0ac3e33](https://github.com/abc873693/ap_common/commit/c0ac3e331b64a436e909a8ec7ab2983974ae37a4))

## 0.0.3

 - **FIX**: pub publish requirement. ([1dc81f7d](https://github.com/abc873693/ap_common/commit/1dc81f7dcf5a1445aa14b66b6d2004b7d94ad6b2))
 - **FIX**: packages version constraint. ([8231a423](https://github.com/abc873693/ap_common/commit/8231a423b237d6f38b3531ec4fc2b06e713a6c51))
 - **FIX**: pub publish requirement. ([839ad892](https://github.com/abc873693/ap_common/commit/839ad892cb67fb04d8c1f877129faa2847c76f77))
 - **FIX**: packages version constraint. ([783781bd](https://github.com/abc873693/ap_common/commit/783781bdb314a93b89415f8de9fb6acdcd38a222))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([803b2dcb](https://github.com/abc873693/ap_common/commit/803b2dcbb37d970de803670c7a76404356c4a651))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([55b2fa00](https://github.com/abc873693/ap_common/commit/55b2fa00ea5fa4dafb15fc19e19b33dd9d72ef92))
 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([304b60fa](https://github.com/abc873693/ap_common/commit/304b60fa245dbd0b1d4d3ae649b5468e9ee46f71))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([8cb047f1](https://github.com/abc873693/ap_common/commit/8cb047f167d6f10eaab063449a88646092faff10))

## 0.0.2+1

 - **FIX**: pub publish requirement. ([839ad892](https://github.com/abc873693/ap_common/commit/839ad892cb67fb04d8c1f877129faa2847c76f77))
 - **FIX**: packages version constraint. ([783781bd](https://github.com/abc873693/ap_common/commit/783781bdb314a93b89415f8de9fb6acdcd38a222))

## 0.0.2

 - **FEAT**: move UI implement to `ap_common_flutter_ui`. ([304b60fa](https://github.com/abc873693/ap_common/commit/304b60fa245dbd0b1d4d3ae649b5468e9ee46f71))
 - **FEAT**: move native platform util implement to `ap_common_flutter_platform`. ([8cb047f1](https://github.com/abc873693/ap_common/commit/8cb047f167d6f10eaab063449a88646092faff10))

## 0.0.1

*  initial release from `ap_common` package separate.