// Trái và phải trong lời hướng dẫn được tính theo phía của người nhảy.
const danceInstructions = <String, String>{
  '01':
      'Đứng hai chân rộng bằng vai, hơi khuỵu gối. Dồn người lên chân phải để rút chân trái '
      'lùi một bước ngắn, rồi đổi trụ và rút chân phải về sau. Giữ hai chân cách nhau khi lùi. '
      'Mỗi lần đặt chân, xoay nhẹ vai, đưa một nắm tay ra trước bụng và kéo khuỷu bên kia về hông.',
  '02':
      'Đặt chân trái chếch lên trước, chân phải ở sau, thân hơi xoay sang phải. '
      'Nhún trên chân sau, đưa chân trước xéo ra ngoài rồi kéo sát vào. '
      'Xoay cả gối và mũi chân theo hướng trượt. Gập khuỷu như đang chạy, '
      'đánh tay từng nhịp ngắn trong khi vai giật nhẹ theo bước.',
  '03':
      'Từ thế chân trái trước, đưa chân phải từ phía sau lên ngang chân trái rồi bước tiếp '
      'bằng chân trái. Khi hai chân mở ra, hạ hông, đổi trụ và bước lùi theo đường vừa đi. '
      'Giữ khuỷu gập, đánh tay đối bên với chân. Cuối lượt lùi, xoay vai chéo để bắt đầu lượt tiến mới.',
  '04':
      'Xoay người chếch sang phải, cúi nhẹ từ hông và nhìn xuống trước chân. '
      'Trụ chân phải, kéo mũi chân trái sượt ra sau rồi nhấc gót lên, như gà vừa bới đất. '
      'Thu chân về dưới hông, đổi trụ và bới tiếp. Hai khuỷu nhô ra hai bên, '
      'bàn tay giữ sát sườn, vai nảy theo lúc đặt chân.',
  '05':
      'Chùng chân trái, đưa chân phải dài sang bên và chạm nhẹ mũi chân xuống. '
      'Thu chân phải, chuyển sức nặng sang phải rồi đưa chân trái ra. '
      'Trong lúc đổi bên, xoay vai để một tay vòng ra sau lưng, tay kia vung thấp ra ngoài. '
      'Giữ tay lỏng để bàn tay đi theo sau vai.',
  '06':
      'Đứng rộng chân và đung đưa trên hai gối chùng. Vươn tay trái ngang vai, '
      'tay phải co trước ngực. Gập cổ tay trái xuống, thu khuỷu về rồi để tay phải vươn ra. '
      'Ở lượt tiếp, đưa bàn tay vươn chéo cao hơn đầu. Hông vẫn lắc ngang trong lúc tay đổi độ cao.',
  '07':
      'Bước chéo từng chân về trước, vừa bước vừa nhún. Ngẩng cằm, đưa hai tay lên '
      'hai bên mặt và hướng ngón trỏ lên cao. Nâng một khuỷu để bàn tay lượn ngang trên trán, '
      'tay kia giữ cạnh má, rồi đổi bên. Mắt dõi theo tay trên, vai và thân uốn theo đường tay.',
  '08':
      'Đặt hai chân rộng hơn vai, giữ bàn chân tại chỗ và nhún sâu bằng cả hai gối. '
      'Ngả ngực, ngẩng mặt, xòe bàn tay phải vươn lên trong khi tay trái cong trước trán. '
      'Uốn cổ tay phải cho bàn tay rủ xuống, rồi vươn tay trái lên thay. '
      'Mỗi lần đổi tay, thân nghiêng nhẹ sang bên.',
  '09':
      'Giữ chân phải hơi trước, chân trái chếch sau, hai gối chùng. '
      'Ưỡn ngực và hướng mặt lên. Dang hai tay thấp ra hai bên, xoay lòng bàn tay lên. '
      'Khi vai phải nâng, để tay phải nổi lên và tay trái hạ xuống, rồi đảo lại. '
      'Giữ chân tại chỗ, dùng nhịp gối để hai cánh tay nhấp nhô.',
  '10':
      'Mở chân và nhún gối. Dựng cẳng tay trái trước mặt, xòe bàn tay, đưa tay phải '
      'từ ngang ngực lướt lên gần cổ tay trái. Cuộn hai cổ tay để tay phải lên cao '
      'và tay trái hạ xuống. Đầu nghiêng theo bàn tay trên. Khi đổi tay, '
      'đưa một chân sang bên rồi thu về dưới người.',
  '11':
      'Đặt chân trái trước, chân phải sau. Đung đưa người từ chân sau lên chân trước, '
      'hai tay mở thành chữ V thấp bên hông. Lúc ngực đưa tới, xoay lòng bàn tay ngửa '
      'và đưa ra trước. Lúc người lùi, úp tay, quét cả hai tay về sau hông. '
      'Nhún gối để nối hai lượt quét.',
  '12':
      'Đứng chân trái trước, chân phải sau, tay phải co sát bụng. '
      'Xoay vai trái ra sau để lấy đà, cánh tay trái duỗi thấp phía sau hông. '
      'Dồn sức lên chân trước và vung tay trái theo vòng cung ra trước, mở bàn tay ở cuối đà. '
      'Lùi người về chân sau để lấy đà quăng tiếp.',
  '13':
      'Giữ chân trái ở trước và chân phải ở sau, nhún qua lại giữa hai chân. '
      'Vươn tay trái thấp ra trước, khép bàn tay rồi kéo khuỷu về sát eo. '
      'Ngay lúc tay trái rút về, đưa tay phải ra đón lượt kế. '
      'Xoay vai theo từng lần kéo, như đang thu từng đoạn lưới về bụng.',
  '14':
      'Trụ chân trái phía trước, cúi người và co gối phải lên. '
      'Mở bàn tay trái, với xuống dọc ống chân trái, mắt nhìn theo các đầu ngón tay. '
      'Ở điểm thấp nhất, nắm tay lại. Đặt chân phải về sau, duỗi người và kéo nắm tay trái '
      'từ dưới gối lên chéo quá đầu. Thả khuỷu xuống để lặp lại.',
  '15':
      'Đứng chân trái hơi trước, nhún gối và đưa hai nắm tay ra như đang giữ một cán dài. '
      'Giữ nắm tay phải cao trước ngực, nắm tay trái thấp trước bụng. '
      'Đẩy tay dưới ra một đoạn rồi kéo về, tay trên làm điểm tựa. '
      'Để chân trái nhích tới theo lần đẩy, chân phải đỡ người khi thu tay.',
  '16':
      'Đưa hai nắm tay ra trước eo, cách nhau bằng bề ngang thân. '
      'Kéo cả hai khuỷu lên và hơi xòe sang hai bên. Chùng gối, ấn đồng thời hai nắm tay '
      'xuống trước đùi như ấn tay bơm. Khi đứng nhích lên, co khuỷu kéo tay trở lại. '
      'Chân trái nhích tới lui theo nhịp bơm.',
  '17':
      'Đặt chân trái trước, nhún và nhấc nhẹ chân phải ở sau. '
      'Từ hai bên hông, dang tay ngang vai, quét lên thành chữ V rồi gập khuỷu đưa bàn tay '
      'vào trước mặt. Hạ bàn tay, để hai cổ tay rủ dưới khuỷu rồi lại dang rộng. '
      'Lặp vòng tay cùng nhịp nhấc chân.',
  '19':
      'Mở chân, hạ hông và nhấc gót để xoay trên phần trước bàn chân. '
      'Xoay hai gối cùng sang một phía, để một chân duỗi chéo ra sau và chân kia chịu lực. '
      'Đổi hướng, đổi chân trụ, vai ngả theo vòng xoay. '
      'Hai tay gập gần ngực rồi nâng dần lên cạnh mặt khi người ngả ra sau.',
  '20':
      'Mở chân rộng, hơi cúi và đặt hai bàn tay thấp ngang hông, lòng bàn tay úp. '
      'Dồn sang chân phải, quét tay phải sát ngang đùi ra ngoài, tay trái thu về bụng. '
      'Chuyển sang chân trái và quét bằng tay trái. '
      'Xoay gối và hông theo bên đang quét, giữ người thấp suốt lượt đổi tay.',
  '21':
      'Đặt chân trái trước, giữ tay phải khum trước bụng. Co tay trái về sau hông, '
      'rồi đưa vai trái tới để vung tay ra trước ngang eo. '
      'Xòe các ngón ở cuối đà như vừa rải một nắm mạ, khép tay khi đưa về. '
      'Nhún chân trước lúc rải và chuyển về chân sau lúc lấy đà.',
  '22':
      'Đặt chân trái trước, chân phải sau và nắm hờ hai tay. '
      'Đưa nắm tay trái ra trước bụng, vòng sang bên trái rồi kéo khuỷu về sau hông. '
      'Đưa nắm tay trở lại phía trước để nối thành vòng khuấy. '
      'Tay phải giữ gần eo, vai trái xoay theo vòng tay, hai gối nhún đều.',
  '23':
      'Chùng gối, mở chân sang bên và nhìn chếch lên. Đưa tay phải từ cạnh má '
      'ra trước rồi hướng ngón trỏ chéo lên cao, tay trái co gần ngực. '
      'Thu tay phải và vươn tay trái theo hướng mắt nhìn. '
      'Mỗi lần vươn, dồn người lên một chân và chạm mũi chân kia sang bên.',
  '24':
      'Bước nhỏ sang ngang, kéo chân sau về gần chân trụ rồi đổi hướng. '
      'Gập hai khuỷu, dựng hai ngón trỏ, một tay gần má và một tay thấp hơn trước ngực. '
      'Lắc vai và đổi độ cao hai bàn tay theo bước. '
      'Ở giữa lượt, ngả người ra sau rồi nghiêng tới khi chân bước về.',
  '25':
      'Hơi cúi người như chuẩn bị chạy bước nhỏ. Nhấc chân phải thấp, đưa tay trái '
      'ra trước ngực và kéo khuỷu phải ra sau. Đặt chân phải xuống, nhấc chân trái '
      'và đổi tay ngay. Giữ hai bàn chân đáp gần dưới hông, '
      'khuỷu gập suốt lượt để vai nảy đều theo từng bước.',
  '26':
      'Bắt đầu bằng bước nhỏ, hai nắm tay gần eo. Kéo khuỷu trái ra sau, '
      'nhấc vai và quay đầu nhanh sang phải. Thu khuỷu về, xoay đầu sang trái '
      'rồi đổi vai. Cho mỗi lần xoay dừng gọn một nhịp trong khi chân vẫn nhún. '
      'Cuối lượt, thả lỏng hai bàn tay và bước rộng ra.',
};
